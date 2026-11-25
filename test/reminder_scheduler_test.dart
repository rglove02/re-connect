import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/backend/contacts_repository.dart';
import 'package:re_connect/backend/interactions_repository.dart';
import 'package:re_connect/backend/reminders/notification_preferences.dart';
import 'package:re_connect/backend/reminders/notification_service.dart';
import 'package:re_connect/backend/reminders/reminder_planner.dart';
import 'package:re_connect/backend/reminders/reminder_scheduler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what would have been scheduled.
class FakeNotifications extends NotificationService {
  final scheduled = <List<PlannedReminder>>[];

  @override
  bool get isSupported => true;

  @override
  Future<bool> areNotificationsAllowed() async => true;

  @override
  Future<void> replaceAll(List<PlannedReminder> plan) async =>
      scheduled.add(plan);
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
