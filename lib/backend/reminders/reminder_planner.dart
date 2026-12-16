import 'dart:math'; 

import 'package:re_connect/models/reminder_interval.dart';

import 'package:re_connect/models/time_slot.dart';
import '../../models/birthday.dart';

import '../contacts_repository.dart' show ContactEntity;

class PlannedReminder {
  const PlannedReminder({
    required this.contactId,
    required this.contactName,
    required this.fireAt,
    this.isShort = false,
    this.isBirthday = false,
    this.birthdayAge,
    this.keepOnly = false,
  });

  final int contactId;
  final String contactName;
  final DateTime fireAt;

  /// Minute-based test reminders, which ignore time slots and the daily limit.
  final bool isShort;

  // Birthday reminder information
  final bool isBirthday;
  final int? birthdayAge;

  // Have an existing pending notification without scheduling it again
  final bool keepOnly;
}

/// A day-based reminder that was planned earlier.
///
/// Once its time has passed it counts as sent.
typedef ReminderRecord = ({int contactId, DateTime fireAt});

class ReminderPlanner {
  const ReminderPlanner({
    this.horizonDays = 90,
    this.shortWindow = 20,
    this.minLeadTime = const Duration(seconds: 5)
  });

  /// How many days ahead day-based reminders are planned.
  final int horizonDays;
  final int shortWindow;
  final Duration minLeadTime;

  static const defaultDailyLimit = 5;
  static const minDailyLimit = 1;
  static const maxDailyLimit = 10;

  // How many reminders may share one fire time.
  static const defaultPerTime = 2;
  static const minPerTime = 1;
  static const maxPerTime = 5;

  /// [windows] must be in day order and not overlap. [alreadyReminded] holds the
  /// reminders already sent, at least the latest for each contact. A contact is
  /// next due one interval after being reached or reminded, whichever is later.
  List<PlannedReminder> plan({
    required Iterable<ContactEntity> contacts,
    required DateTime now,
    required Map<int, DateTime?> lastContactedAt,
    required int budget,
    List<TimeWindow>? windows,
    int dailyLimit = defaultDailyLimit,
    int perTime = defaultPerTime,
    Iterable<ReminderRecord> alreadyReminded = const [],
  }) {
    final short = <PlannedReminder>[];
    final daily = <ContactEntity>[];

    for (final c in contacts) {
      if (!c.notificationsEnabled) {
        continue;
      }

      if (ReminderInterval.isShort(c.reminderIntervalMinutes)) {
        short.addAll(_shortOccurences(c, now, lastContactedAt[c.id]));
      } else {
        daily.add(c);
      }
    }

    final all = <PlannedReminder>[
      ...short,
      ..._dailyOccurrences(
        contacts: daily,
        now: now,
        lastContactedAt: lastContactedAt,
        windows: windows ?? TimeSlot.windowsFor(const {}),
        dailyLimit: dailyLimit.clamp(minDailyLimit, maxDailyLimit),
        perTime: perTime.clamp(minPerTime, maxPerTime),
        alreadyReminded: alreadyReminded,
      ),
    ]..sort((a, b) {
        final byTime = a.fireAt.compareTo(b.fireAt);
        return byTime != 0 ? byTime : a.contactId.compareTo(b.contactId);
      });

    return all.take(budget).toList(growable: false);
  }

  // Plans birthday reminders independently of reach-out reminders
  List<PlannedReminder> planBirthdays({
    required Iterable<ContactEntity> contacts,
    required DateTime now,
    required int budget,
    Duration lateDeliveryAllowance = const Duration(hours: 2),
  }) {
    final reminders = <PlannedReminder>[];

    for (final contact in contacts) {
      final birthday = contact.birthday;

      if (birthday == null) continue;

      void addBirthday(DateTime date, {bool keepOnly = false}) {
        reminders.add(
          PlannedReminder(
            contactId: contact.id,
            contactName: contact.name,
            fireAt: DateTime(date.year, date.month, date.day, 9),
            isBirthday: true,
            birthdayAge: Birthday.ageOn(birthday, date),
            keepOnly: keepOnly,
          ),
        );
      }

      var date = Birthday.nextOccurrence(birthday, now: now);

      if (date == null) continue;

      // Allows birthday reminders to use short intervals for testing, can delete after testing
      if (ReminderInterval.isShort(contact.reminderIntervalMinutes)) {
        final age = Birthday.ageOn(birthday, date);

        for (final reminder in _shortOccurences(contact, now, null)) {
          reminders.add(
            PlannedReminder(
              contactId: contact.id,
              contactName: contact.name,
              fireAt: reminder.fireAt,
              isShort: true,
              isBirthday: true,
              birthdayAge: age,
            ),
          );
        }

        continue;
      }
      //until here

      final fireAt = DateTime(date.year, date.month, date.day, 9);

      if (!fireAt.isAfter(now)) {
        // Keep today's notification if Android may still deliver it.
        if (now.difference(fireAt) <= lateDeliveryAllowance) {
          addBirthday(date, keepOnly: true);
        }

        // Schedule next year's birthday.
        date = Birthday.nextOccurrence(
          birthday,
          now: DateTime(date.year + 1, 1, 1),
        );

        if (date == null) continue;
      }

      addBirthday(date);
    }

    reminders.sort((a, b) {
      final byTime = a.fireAt.compareTo(b.fireAt);
      return byTime != 0
          ? byTime
          : a.contactId.compareTo(b.contactId);
    });

    return reminders.take(budget).toList();
  }

  List<PlannedReminder> _shortOccurences(ContactEntity c, DateTime now, DateTime? lastContact) {
    final every = Duration(minutes: c.reminderIntervalMinutes);
    final anchor = lastContact ?? c.createdAt;
    final earliest = now.add(minLeadTime);

    final elapsed = earliest.difference(anchor);
    var k = elapsed.isNegative ? 1 : (elapsed.inMicroseconds ~/ every.inMicroseconds) + 1;

    return [
      for (var i = 0; i < shortWindow; i++)
      PlannedReminder(
        contactId: c.id,
        contactName: c.name,
        fireAt: anchor.add(every * (k + i)),
        isShort: true,
      )
    ];
  }

  /// Walks forward one reminder day at a time. Each day takes the longest
  /// overdue contacts up to the daily limit; the rest roll to the next day.
  List<PlannedReminder> _dailyOccurrences({
    required List<ContactEntity> contacts,
    required DateTime now,
    required Map<int, DateTime?> lastContactedAt,
    required List<TimeWindow> windows,
    required int dailyLimit,
    required int perTime,
    required Iterable<ReminderRecord> alreadyReminded,
  }) {
    final today = reminderDayOf(now);
    final earliest = now.add(minLeadTime);

    var sentToday = 0;
    final lastReminded = <int, DateTime>{};
    for (final r in alreadyReminded) {
      if (r.fireAt.isAfter(now)) continue;
      final day = reminderDayOf(r.fireAt);
      if (day == today) sentToday++;
      final latest = lastReminded[r.contactId];
      if (latest == null || day.isAfter(latest)) {
        lastReminded[r.contactId] = day;
      }
    }

    final nextDue = <int, DateTime>{};
    for (final c in contacts) {
      var anchor = reminderDayOf(lastContactedAt[c.id] ?? c.createdAt);
      // Without this, a resync would put the same overdue contacts first every
      // day and others would never get a turn.
      final reminded = lastReminded[c.id];
      if (reminded != null && reminded.isAfter(anchor)) {
        anchor = reminded;
      }
      nextDue[c.id] = _addDays(
        anchor,
        ReminderInterval.days(c.reminderIntervalMinutes),
      );
    }

    final positions = _positionMinutes(windows, (dailyLimit / perTime).ceil());
    final planned = <PlannedReminder>[];

    for (var offset = 0; offset < horizonDays; offset++) {
      final day = _addDays(today, offset);
      final isToday = offset == 0;

      // Fire times still ahead of us, in the order they should be filled.
      final times = [
        for (final index in _spreadOrder(positions.length))
          DateTime(day.year, day.month, day.day, 0, positions[index]),
      ].where((t) => t.isAfter(earliest)).toList();

      final queue = [
        for (final c in contacts)
          if (!nextDue[c.id]!.isAfter(day)) c,
      ]..sort((a, b) {
          final byDue = nextDue[a.id]!.compareTo(nextDue[b.id]!);
          return byDue != 0 ? byDue : a.id.compareTo(b.id);
        });

      final remaining = dailyLimit - (isToday ? sentToday : 0);
      final take = max(0, [remaining, times.length * perTime, queue.length].reduce(min));

      for (var i = 0; i < take; i++) {
        final c = queue[i];
        planned.add(PlannedReminder(
          contactId: c.id,
          contactName: c.name,
          fireAt: times[i ~/ perTime],
        ));
        nextDue[c.id] = _addDays(
          day,
          ReminderInterval.days(c.reminderIntervalMinutes),
        );
      }
    }
    return planned;
  }

  /// Joins [windows] into one timeline, cuts it into [count] equal parts and
  /// returns the minute at the middle of each part.
  List<int> _positionMinutes(List<TimeWindow> windows, int count) {
    final total = windows.fold(0, (sum, w) => sum + w.length);

    return [
      for (var i = 0; i < count; i++)
        _minuteAt(windows, (2 * i + 1) * total ~/ (2 * count)),
    ];
  }

  int _minuteAt(List<TimeWindow> windows, int offset) {
    var left = offset;
    for (final w in windows) {
      if (left < w.length) {
        return w.startMinute + left;
      }
      left -= w.length;
    }
    return windows.last.endMinute;
  }

  /// Every other position first, then the gaps (for 5: 0, 2, 4, 1, 3), so a
  /// day with few reminders is not bunched together.
  List<int> _spreadOrder(int count) => [
    for (var i = 0; i < count; i += 2) i,
    for (var i = 1; i < count; i += 2) i,
  ];

  // Calendar arithmetic, so daylight saving changes cannot shift the date.
  DateTime _addDays(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);
}
