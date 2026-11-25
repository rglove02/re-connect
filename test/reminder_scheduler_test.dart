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

  @override
  bool get isSupported => true;

  @override
  Future<bool> areNotificationsAllowed() async => true;

  @override
  Future<void> replaceAll(
    List<PlannedReminder> plan, {
    List<ReminderRecord> keep = const [],
    bool exact = false,
  }) async => scheduled.add(plan);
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

  ReminderScheduler scheduler() => ReminderScheduler(
    notifications: notifications,
    interactions: FakeInteractions(),
    preferences: preferences,
    loadContacts: () async {
      contactLoads++;
      return <ContactEntity>[];
    },
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    notifications = FakeNotifications();
    preferences = NotificationPreferences();
    contactLoads = 0;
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

    await scheduler().sync();

    expect(await preferences.loadPlan(), [past]);
  });

  test('turning push off cancels reminders and plans nothing', () async {
    await preferences.savePushEnabled(false);

    await scheduler().sync();

    expect(notifications.scheduled, [isEmpty]);
    expect(contactLoads, 0);
  });

  test('with push on, reminders are planned', () async {
    await scheduler().sync();

    expect(contactLoads, 1);
  });
}
