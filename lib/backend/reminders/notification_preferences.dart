import 'package:shared_preferences/shared_preferences.dart';

import '../../models/time_slot.dart';
import 'reminder_planner.dart';

class NotificationSettings {
  const NotificationSettings({
    this.slots = const {},
    this.dailyLimit = ReminderPlanner.defaultDailyLimit,
    this.perTime = ReminderPlanner.defaultPerTime,
    this.mutedRelationships = const {},
  });

  /// The chosen time slots. Empty means [TimeSlot.defaults] are used.
  final Set<TimeSlot> slots;
  final int dailyLimit;

  /// The most reminders that arrive at the same time.
  final int perTime;

  /// Relationships with reminders turned off, as [relationshipKey] values.
  final Set<String> mutedRelationships;

  /// Relationship names are matched ignoring case and outer spaces.
  static String relationshipKey(String name) => name.trim().toLowerCase();

  bool isMuted(String relationship) =>
      mutedRelationships.contains(relationshipKey(relationship));

  /// A copy with reminders for [relationship] turned on or off.
  NotificationSettings withRelationship(
    String relationship, {
    required bool enabled,
  }) {
    final muted = {...mutedRelationships};
    final key = relationshipKey(relationship);
    enabled ? muted.remove(key) : muted.add(key);
    return copyWith(mutedRelationships: muted);
  }

  NotificationSettings copyWith({
    Set<TimeSlot>? slots,
    int? dailyLimit,
    int? perTime,
    Set<String>? mutedRelationships,
  }) => NotificationSettings(
    slots: slots ?? this.slots,
    dailyLimit: dailyLimit ?? this.dailyLimit,
    perTime: perTime ?? this.perTime,
    mutedRelationships: mutedRelationships ?? this.mutedRelationships,
  );
}

/// The user's notification choices, saved on the device. Also keeps the last
/// day-based plan, so that a resync does not repeat reminders already sent.
class NotificationPreferences {
  static const _pushEnabledKey = 'notifications.push_enabled';
  static const _birthdayEnabledKey = 'notifications.birthdays_enabled';
  static const _slotsKey = 'notifications.slots';
  static const _dailyLimitKey = 'notifications.daily_limit';
  static const _perTimeKey = 'notifications.per_time';
  static const _planKey = 'notifications.plan';
  static const _mutedKey = 'notifications.muted_relationships';

  Future<bool> loadPushEnabled() async {
    final store = await SharedPreferences.getInstance();
    return store.getBool(_pushEnabledKey) ?? true;
  }

  Future<void> savePushEnabled(bool enabled) async {
    final store = await SharedPreferences.getInstance();

    // Preserve the birthday preference before changing reach-out notifications
    if (!store.containsKey(_birthdayEnabledKey)) {
      await store.setBool(
        _birthdayEnabledKey,
        store.getBool(_pushEnabledKey) ?? true,
      );
    }

    await store.setBool(_pushEnabledKey, enabled);
  }

  // Loads whether birthday reminders are enabled
  Future<bool> loadBirthdayEnabled() async {
    final store = await SharedPreferences.getInstance();

    return store.getBool(_birthdayEnabledKey) ??
        store.getBool(_pushEnabledKey) ??
        true;
  }

  // Saves the birthday reminder preference
  Future<void> saveBirthdayEnabled(bool enabled) async {
    final store = await SharedPreferences.getInstance();
    await store.setBool(_birthdayEnabledKey, enabled);
  }

  Future<NotificationSettings> loadSettings() async {
    final store = await SharedPreferences.getInstance();
    final slots = store.getStringList(_slotsKey) ?? const [];
    return NotificationSettings(
      slots: {
        for (final slot in TimeSlot.values)
          if (slots.contains(slot.name)) slot,
      },
      dailyLimit: store.getInt(_dailyLimitKey) ??
          ReminderPlanner.defaultDailyLimit,
      perTime: store.getInt(_perTimeKey) ?? ReminderPlanner.defaultPerTime,
      mutedRelationships: {...?store.getStringList(_mutedKey)},
    );
  }

  Future<void> saveSettings(NotificationSettings settings) async {
    final store = await SharedPreferences.getInstance();
    await store.setStringList(
      _slotsKey,
      [for (final slot in settings.slots) slot.name],
    );
    await store.setInt(_dailyLimitKey, settings.dailyLimit);
    await store.setInt(_perTimeKey, settings.perTime);
    await store.setStringList(
      _mutedKey,
      settings.mutedRelationships.toList(),
    );
  }

  // Each entry is stored as "contactId:millisecondsSinceEpoch".
  Future<List<ReminderRecord>> loadPlan() async {
    final store = await SharedPreferences.getInstance();
    await store.reload();
    final records = <ReminderRecord>[];
    for (final entry in store.getStringList(_planKey) ?? const <String>[]) {
      final parts = entry.split(':');
      if (parts.length != 2) continue;
      final contactId = int.tryParse(parts[0]);
      final millis = int.tryParse(parts[1]);
      if (contactId == null || millis == null) continue;
      records.add((
        contactId: contactId,
        fireAt: DateTime.fromMillisecondsSinceEpoch(millis),
      ));
    }
    return records;
  }

  Future<void> savePlan(List<ReminderRecord> plan) async {
    final store = await SharedPreferences.getInstance();
    await store.setStringList(_planKey, [
      for (final r in plan) '${r.contactId}:${r.fireAt.millisecondsSinceEpoch}',
    ]);
  }

  // Clears all saved notification preferences
  Future<void> clearAll() async {
    final store = await SharedPreferences.getInstance();

    await store.remove(_pushEnabledKey);
    await store.remove(_birthdayEnabledKey);
    await store.remove(_slotsKey);
    await store.remove(_dailyLimitKey);
    await store.remove(_perTimeKey);
    await store.remove(_planKey);
    await store.remove(_mutedKey);
  }
}
