import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/backend/contacts_repository.dart';
import 'package:re_connect/backend/interactions_repository.dart';
import 'package:re_connect/backend/reminders/notification_preferences.dart';
import 'package:re_connect/backend/reminders/notification_service.dart';
import 'package:re_connect/backend/reminders/reminder_planner.dart';
import 'package:re_connect/backend/reminders/reminder_scheduler.dart';
import 'package:re_connect/models/time_slot.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what would have been scheduled.
class FakeNotifications extends NotificationService {
  final scheduled = <List<PlannedReminder>>[];
  final refreshTimes = <DateTime?>[];

  @override
  int get maxPending => limit;
  int limit = 200;

  @override
  bool get isSupported => true;

  @override
  Future<bool> areNotificationsAllowed() async => true;

  @override
  Future<void> replaceAll(
    List<PlannedReminder> plan, {
    List<ReminderRecord> keep = const [],
    bool exact = false,
    DateTime? refreshAt,
  }) async {
    scheduled.add(plan);
    refreshTimes.add(refreshAt);
  }
}

class FakeInteractions implements InteractionsRepository {
  @override
  Future<DateTime?> lastInteractionAt(int contactId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeNotifications notifications;
  late NotificationPreferences preferences;
  late int contactLoads;
  late List<ContactEntity> saved;

  ReminderScheduler scheduler([DateTime? now]) => ReminderScheduler(
    notifications: notifications,
    interactions: FakeInteractions(),
    preferences: preferences,
    loadContacts: () async {
      contactLoads++;
      return saved;
    },
    clock: () => now ?? DateTime(2026, 11, 25, 6),
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    notifications = FakeNotifications();
    preferences = NotificationPreferences();
    contactLoads = 0;
    saved = [];
  });

  ContactEntity contact(int id, [String relationship = '']) => ContactEntity(
    id: id,
    name: 'Contact $id',
    relationshipLabel: relationship,
    reminderIntervalMinutes: 14 * 24 * 60,
    notes: '',
    countsAsContactPlatforms: const {},
    notificationsEnabled: true,
    createdAt: DateTime(2026, 1, 1),
  );

  test('asks to open the app a day after the last reminder', () async {
    saved = [contact(1), contact(2)];

    await scheduler().sync();

    final last = notifications.scheduled.single.last.fireAt;
    expect(
      notifications.refreshTimes.single,
      DateTime(last.year, last.month, last.day + 1, last.hour, last.minute),
    );
  });

  test('leaves room for the notice in the pending limit', () async {
    saved = [for (var id = 1; id <= 30; id++) contact(id)];
    notifications.limit = 10;

    await scheduler().sync();

    expect(notifications.scheduled.single, hasLength(9));
    expect(notifications.refreshTimes.single, isNotNull);
  });

  test('no notice when there is nothing to remind about', () async {
    await scheduler().sync();

    expect(notifications.refreshTimes, [null]);
  });

  test('turning push off schedules no notice', () async {
    saved = [contact(1)];
    await preferences.savePushEnabled(false);
    await preferences.saveBirthdayEnabled(false);

    await scheduler().sync();

    expect(notifications.refreshTimes, [null]);
  });

  test('a switched off relationship gets no reminders', () async {
    saved = [contact(1, 'Family'), contact(2, 'Friend'), contact(3)];
    await preferences.saveSettings(
      const NotificationSettings().withRelationship(' family', enabled: false),
    );

    await scheduler().sync();

    expect(
      {for (final r in notifications.scheduled.single) r.contactId},
      {2, 3},
    );
  });

  test('switching a relationship back on restores its reminders', () async {
    saved = [contact(1, 'Family')];
    final off = const NotificationSettings()
        .withRelationship('Family', enabled: false);
    await preferences.saveSettings(off);
    await scheduler().sync();

    await preferences.saveSettings(
      off.withRelationship('Family', enabled: true),
    );
    await scheduler().sync();

    expect(notifications.scheduled.first, isEmpty);
    expect(notifications.scheduled.last, isNotEmpty);
  });

  test('who was reminded is remembered on later days', () async {
    saved = [for (var id = 1; id <= 7; id++) contact(id)];

    await scheduler(DateTime(2026, 11, 25, 6)).sync();
    await scheduler(DateTime(2026, 11, 26, 6)).sync();
    await scheduler(DateTime(2026, 11, 27, 6)).sync();

    // The first sync's 5 are not planned again, so only 6 and 7 are left.
    expect(notifications.scheduled[1].take(2).map((r) => r.contactId), [6, 7]);
    expect(
      notifications.scheduled.last.first.fireAt.isAfter(DateTime(2026, 12, 8)),
      isTrue,
    );
    final stored = await preferences.loadPlan();
    expect(
      {for (final r in stored) r.contactId},
      {1, 2, 3, 4, 5, 6, 7},
    );
  });

  test('push notifications are on by default', () async {
    expect(await preferences.loadPushEnabled(), isTrue);
  });

  test('the push choice is saved', () async {
    await preferences.savePushEnabled(false);

    expect(await NotificationPreferences().loadPushEnabled(), isFalse);
  });

  test('time slot settings are saved', () async {
    await preferences.saveSettings(
      const NotificationSettings(
        slots: {TimeSlot.night},
        dailyLimit: 8,
        perTime: 3,
      ),
    );

    final loaded = await NotificationPreferences().loadSettings();

    expect(loaded.slots, {TimeSlot.night});
    expect(loaded.dailyLimit, 8);
    expect(loaded.perTime, 3);
  });

  test('the plan is saved', () async {
    final record = (contactId: 4, fireAt: DateTime(2026, 11, 25, 7, 20));
    await preferences.savePlan([record]);

    expect(await NotificationPreferences().loadPlan(), [record]);
  });

  test('turning push off forgets reminders that never fired', () async {
    final past = (contactId: 1, fireAt: DateTime(2000));
    await preferences.savePlan(
      [past, (contactId: 2, fireAt: DateTime(2100))],
    );
    await preferences.savePushEnabled(false);
    await preferences.saveBirthdayEnabled(false);

    await scheduler().sync();

    expect(await preferences.loadPlan(), [past]);
  });

  test('turning push off cancels reminders and plans nothing', () async {
    await preferences.savePushEnabled(false);
    await preferences.saveBirthdayEnabled(false);

    await scheduler().sync();

    expect(notifications.scheduled, [isEmpty]);
    expect(contactLoads, 0);
  });

  test('with push on, reminders are planned', () async {
    await scheduler().sync();

    expect(contactLoads, 1);
  });
}
