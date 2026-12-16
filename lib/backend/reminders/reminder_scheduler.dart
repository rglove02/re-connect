import 'package:flutter/foundation.dart';

import '../../models/time_slot.dart';
import '../contacts_repository.dart' show ContactEntity;
import '../interactions_repository.dart';
import 'notification_preferences.dart';
import 'notification_service.dart';
import 'reminder_planner.dart';

class ReminderScheduler {
  ReminderScheduler({
    required NotificationService notifications,
    required InteractionsRepository interactions,
    required Future<List<ContactEntity>> Function() loadContacts,
    required NotificationPreferences preferences,
    ReminderPlanner planner = const ReminderPlanner(),
    DateTime Function() clock = DateTime.now,
  }) : _notifications = notifications,
  _interactions = interactions,
  _loadContacts = loadContacts,
  _preferences = preferences,
  _planner = planner,
  _clock = clock;

  final NotificationService _notifications;
  final InteractionsRepository _interactions;
  final Future<List<ContactEntity>> Function() _loadContacts;
  final NotificationPreferences _preferences;
  final ReminderPlanner _planner;
  final DateTime Function() _clock;

  /// How long after its fire time Android may still deliver a reminder.
  static const _lateDeliveryAllowance = Duration(hours: 2);

  Future<void> _queue = Future<void>.value();
  Future<void> sync() {
    final run = _queue.then((_) => _run());
    _queue = run;
    return run;
  }

  Future<void> _run() async {
    try {
      if (!_notifications.isSupported) {
        return;
      }
      final reachOutEnabled = await _preferences.loadPushEnabled();
      final birthdayEnabled = await _preferences.loadBirthdayEnabled();

      if (!reachOutEnabled && !birthdayEnabled) {
        // Cancels everything that is still pending.
        await _notifications.replaceAll(const []);
        await _forgetUpcoming();
        return;
      }
      if (!await _notifications.areNotificationsAllowed()) {
        await _forgetUpcoming();
        return;
      }

      final contacts = await _loadContacts();
      final settings = await _preferences.loadSettings();
      final enabled = contacts
          .where((c) =>
              reachOutEnabled &&
              c.notificationsEnabled &&
              !settings.isMuted(c.relationshipLabel))
          .toList();

      final lastContactedAt = <int, DateTime?>{};
      for (final c in enabled) {
        lastContactedAt[c.id] = await _interactions.lastInteractionAt(c.id);
      }

      final now = _clock();
      final today = reminderDayOf(now);
      final sent = _latestSent(await _preferences.loadPlan(), now);

      // Reminders that are due but may not have been delivered yet. They stay
      // scheduled unless the contact was turned off or reached today.
      final stillWanted = sent.where((r) {
        if (now.difference(r.fireAt) > _lateDeliveryAllowance ||
            !lastContactedAt.containsKey(r.contactId)) {
          return false;
        }
        final last = lastContactedAt[r.contactId];
        return last == null || reminderDayOf(last).isBefore(today);
      }).toList();

      // Leave room for pending reminders and the refresh notice
      final budget = (_notifications.maxPending - 1 - stillWanted.length)
          .clamp(0, _notifications.maxPending)
          .toInt();

      // Plan birthdays separately, leaving room for regular reminders
      final birthdayPlan = birthdayEnabled
        ? _planner.planBirthdays(
            contacts: contacts,
            now: now,
            budget: enabled.isEmpty
                ? _notifications.maxPending - 1
                : (_notifications.maxPending - 1) ~/ 2,
          )
        : <PlannedReminder>[];

      final plan = _planner.plan(
        contacts: enabled,
        now: now,
        lastContactedAt: lastContactedAt,
        budget: budget - birthdayPlan.length,
        windows: TimeSlot.windowsFor(settings.slots),
        dailyLimit: settings.dailyLimit,
        perTime: settings.perTime,
        alreadyReminded: sent,
      );

      final lastDaily = plan.where((r) => !r.isShort).lastOrNull;

      // If there are only birthday reminders, use the next birthday
      // to determine when to ask the user to reopen the app
      final nextBirthday = birthdayPlan
          .where((r) => !r.keepOnly)
          .firstOrNull;

      final refreshAfter = lastDaily ?? nextBirthday;

      await _notifications.replaceAll(
        [...plan, ...birthdayPlan],
        keep: stillWanted,
        refreshAt:
            refreshAfter == null ? null : _refreshNoticeTime(refreshAfter.fireAt),
      );
      await _preferences.savePlan([
        ...sent,
        for (final r in plan)
          if (!r.isShort) (contactId: r.contactId, fireAt: r.fireAt),
      ]);
    } catch (e, s) {
      debugPrint('Reminder sync failed: $e\n$s');
    }
  }

  // A day after the last planned reminder, at the same time of day, so it
  // stays inside the user's time slots. Opening the app moves it later.
  DateTime _refreshNoticeTime(DateTime last) => DateTime(
    last.year,
    last.month,
    last.day + 1,
    last.hour,
    last.minute,
  );

  // The most recent reminder already sent to each contact.
  List<ReminderRecord> _latestSent(List<ReminderRecord> plan, DateTime now) {
    final latest = <int, ReminderRecord>{};
    for (final r in plan) {
      if (r.fireAt.isAfter(now)) continue;
      final other = latest[r.contactId];
      if (other == null || r.fireAt.isAfter(other.fireAt)) {
        latest[r.contactId] = r;
      }
    }
    return latest.values.toList();
  }

  // Reminders that will not be shown must not count as sent later on.
  Future<void> _forgetUpcoming() async {
    await _preferences.savePlan(
      _latestSent(await _preferences.loadPlan(), _clock()),
    );
  }

  // TEMP: debug helper, remove when done.
  // Prints what is currently planned.
  Future<void> debugLogPlan() async {
    await sync();
    final names = {for (final c in await _loadContacts()) c.id: c.name};
    final today = reminderDayOf(_clock());
    final plan = [
      for (final r in await _preferences.loadPlan())
        if (!reminderDayOf(r.fireAt).isBefore(today)) r,
    ];
    debugPrint('Day-based plan (${plan.length} entries):');
    for (final r in plan) {
      debugPrint('  ${r.fireAt}  ${names[r.contactId] ?? r.contactId}');
    }
    if (plan.isNotEmpty && plan.last.fireAt.isAfter(_clock())) {
      debugPrint('  ${_refreshNoticeTime(plan.last.fireAt)}  (open the app notice)');
    }
  }

  // TEMP: debug helper, remove when done.
  // Treats every contact as overdue and squeezes today's reminders into the next
  // few minutes. The next sync (for example on app resume) replaces them.
  Future<List<PlannedReminder>> debugCompressedDay() async {
    await _queue;
    final settings = await _preferences.loadSettings();
    final contacts = (await _loadContacts())
        .where((c) => !settings.isMuted(c.relationshipLabel))
        .toList();
    final now = _clock();
    final day = reminderDayOf(now);
    final minute = (now.day == day.day ? 0 : 24 * 60) +
        now.hour * 60 +
        now.minute;
    // Two minutes for each separate fire time.
    final length = 2 * (settings.dailyLimit / settings.perTime).ceil();

    final plan = const ReminderPlanner(horizonDays: 1).plan(
      contacts: contacts,
      now: now,
      lastContactedAt: {for (final c in contacts) c.id: DateTime(2000)},
      budget: _notifications.maxPending,
      windows: [TimeWindow(minute + 1, minute + 1 + length)],
      dailyLimit: settings.dailyLimit,
      perTime: settings.perTime,
    );
    final lastDaily = plan.where((r) => !r.isShort).lastOrNull;
    await _notifications.replaceAll(
      plan,
      exact: true,
      // Shortly after the batch, so the notice can be tested too.
      refreshAt: lastDaily?.fireAt.add(const Duration(minutes: 2)),
    );
    return plan;
  }
}
