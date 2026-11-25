import 'package:flutter/foundation.dart';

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
      if (!await _preferences.loadPushEnabled()) {
        // Cancels everything that is still pending.
        await _notifications.replaceAll(const []);
        return;
      }
      if (!await _notifications.areNotificationsAllowed()) {
        return;
      }

      final contacts = await _loadContacts();
      final enabled = contacts.where((c) => c.notificationsEnabled).toList();

      final lastContactedAt = <int, DateTime?>{};
      for (final c in enabled) {
        lastContactedAt[c.id] = await _interactions.lastInteractionAt(c.id);
      }

      final plan = _planner.plan(
        contacts: enabled,
        now: _clock(),
        lastContactedAt: lastContactedAt,
        budget: _notifications.maxPending,
      );
      await _notifications.replaceAll(plan);
    } catch (e, s) {
      debugPrint('Reminder sync failed: $e\n$s');
    }
  }
}