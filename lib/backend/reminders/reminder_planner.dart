import 'package:re_connect/models/reminder_interval.dart';

import '../contacts_repository.dart' show ContactEntity;

class PlannedReminder {
  const PlannedReminder({
    required this.contactId,
    required this.contactName,
    required this.fireAt,
  });

  final int contactId;
  final String contactName;
  final DateTime fireAt;
}

class ReminderPlanner {
  const ReminderPlanner({
    this.reminderHour = 10,
    this.longWindow = 3,
    this.shortWindow = 20,
    this.maxLongRemindersPerDay = 5,
    this.minLeadTime = const Duration(seconds: 5)
  });

  final int reminderHour;
  final int longWindow;
  final int shortWindow;
  final int maxLongRemindersPerDay;
  final Duration minLeadTime;

  List<PlannedReminder> plan({
    required Iterable<ContactEntity> contacts,
    required DateTime now,
    required Map<int, DateTime?> lastContactedAt,
    required int budget,  
  }) {
    final short = <PlannedReminder>[];
    final longCandidates = <_LongCandidate>[];

    for (final c in contacts) {
      if (!c.notificationsEnabled) {
        continue;
      }

      if (ReminderInterval.isShort(c.reminderIntervalMinutes)) {
        short.addAll(_shortOccurences(c, now, lastContactedAt[c.id]));
      } else {
        longCandidates.addAll(_longOccurences(c, now, lastContactedAt[c.id]));
      }
    }

    final all = <PlannedReminder>[...short, ..._capPerDay(longCandidates)]
      ..sort((a, b) {
        final byTime = a.fireAt.compareTo(b.fireAt);
        return byTime != 0 ? byTime : a.contactId.compareTo(b.contactId);
      });

    return all.take(budget).toList(growable: false);
  }

  List<PlannedReminder> _shortOccurences(ContactEntity c, DateTime now, DateTime? lastContact) {
    final every = Duration(minutes: c.reminderIntervalMinutes);
    final anchor = lastContact ?? c.createdAt;
    final earliest = now.add(minLeadTime);
    
    final elapsed = earliest.difference(anchor);
    var k = elapsed.isNegative ? 1 : (elapsed.inMicroseconds ~/ every.inMicroseconds) + 1;

    return [
      for (var i = 1; i <= shortWindow; i++)
      PlannedReminder(
        contactId: c.id,
        contactName: c.name,
        fireAt: anchor.add(every * (k + i))
      )
    ];
  }

  List<_LongCandidate> _longOccurences(
    ContactEntity c, DateTime now, DateTime? lastContact
  ) {
    final days = ReminderInterval.days(c.reminderIntervalMinutes);
    final anchor = lastContact ?? c.createdAt;

    final due = DateTime(anchor.year, anchor.month, anchor.day + days, reminderHour);
    final earliest = now.add(minLeadTime);

    var first = due;
    if (first.isBefore(earliest)) {
      first = DateTime(now.year, now.month, now.day, reminderHour);
      if (first.isBefore(earliest)) {
        first = DateTime(now.year, now.month, now.day + 1, reminderHour);
      }
    }

    return [
      for (var i = 0; i < longWindow; i++)
        _LongCandidate(
          dueAt: due,
          reminder: PlannedReminder(
            contactId: c.id, contactName: c.name, fireAt: DateTime(
              first.year,
              first.month,
              first.day + i * days,
              reminderHour,
            )
          )
        )
    ];
  }

  List<PlannedReminder> _capPerDay(List<_LongCandidate> candidates) {
    final byDay = <int, List<_LongCandidate>>{};
    for (final c in candidates) {
      final t = c.reminder.fireAt;
      byDay.putIfAbsent(t.year * 10000 + t.month * 100 + t.day, () => []).add(c);
    }

    final kept = <PlannedReminder>[];
    for (final group in byDay.values) {
      group.sort((a, b) {
        final byDue = a.dueAt.compareTo(b.dueAt);
        return byDue != 0
          ? byDue : a.reminder.contactId.compareTo(b.reminder.contactId);
      });
      kept.addAll(group.take(maxLongRemindersPerDay).map((c) => c.reminder));
    }
    return kept;
  }
}

class _LongCandidate {
  const _LongCandidate({required this.reminder, required this.dueAt});

  final PlannedReminder reminder;
  final DateTime dueAt;
}