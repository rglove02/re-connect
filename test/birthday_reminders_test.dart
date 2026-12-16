import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/backend/contacts_repository.dart';
import 'package:re_connect/backend/phone_contacts_service.dart';
import 'package:re_connect/backend/interactions_repository.dart';
import 'package:re_connect/backend/reminders/notification_preferences.dart';
import 'package:re_connect/backend/reminders/notification_service.dart';
import 'package:re_connect/backend/reminders/reminder_planner.dart';
import 'package:re_connect/backend/reminders/reminder_scheduler.dart';
import 'package:re_connect/database/app_database.dart';
import 'package:re_connect/models/birthday.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Records scheduled notifications without using an actual device
class FakeNotifications extends NotificationService {
  final scheduled = <List<PlannedReminder>>[];
  final kept = <List<ReminderRecord>>[];

  int limit = 200;

  @override
  int get maxPending => limit;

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
    kept.add(keep);
  }
}

// Simulates contacts without previous interactions
class FakeInteractions implements InteractionsRepository {
  @override
  Future<DateTime?> lastInteractionAt(int contactId) async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeNotifications notifications;
  late NotificationPreferences preferences;
  late List<ContactEntity> saved;

  ReminderScheduler scheduler([DateTime? now]) => ReminderScheduler(
    notifications: notifications,
    interactions: FakeInteractions(),
    preferences: preferences,
    loadContacts: () async => saved,
    clock: () => now ?? DateTime(2026, 11, 25, 6),
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    notifications = FakeNotifications();
    preferences = NotificationPreferences();
    saved = [];
  });

  // Creates a test contact with an optional birthday
  ContactEntity contact(
    int id, {
    String? birthday,
    bool notificationsEnabled = true,
  }) => ContactEntity(
    id: id,
    name: 'Contact $id',
    relationshipLabel: 'Friend',
    birthday: birthday,
    reminderIntervalMinutes: 14 * 24 * 60,
    notes: '',
    countsAsContactPlatforms: const {},
    notificationsEnabled: notificationsEnabled,
    createdAt: DateTime(2026, 1, 1),
  );

  // Test 1: Birthday validation
  test('validates birthdays with and without years', () {
    expect(Birthday.isValid('11-26'), isTrue);
    expect(Birthday.isValid('2000-11-26'), isTrue);
    expect(Birthday.isValid('02-29'), isTrue);
    expect(Birthday.isValid('2024-02-29'), isTrue);

    expect(Birthday.isValid('2023-02-29'), isFalse);
    expect(Birthday.isValid('02-30'), isFalse);
    expect(Birthday.isValid('13-01'), isFalse);
    expect(Birthday.isValid('04-31'), isFalse);
  });

  // Test 2: Birthday notification titles
  test('formats birthday reminder ages correctly', () {
    expect(Birthday.reminderSuffix(null), "'s birthday!");
    expect(Birthday.reminderSuffix(21), "'s 21st birthday!");
    expect(Birthday.reminderSuffix(22), "'s 22nd birthday!");
    expect(Birthday.reminderSuffix(23), "'s 23rd birthday!");
    expect(Birthday.reminderSuffix(24), "'s 24th birthday!");
    expect(Birthday.reminderSuffix(11), "'s 11th birthday!");
    expect(Birthday.reminderSuffix(12), "'s 12th birthday!");
    expect(Birthday.reminderSuffix(13), "'s 13th birthday!");
  });

  // Test 3: Birthday data is stored and updated correctly
  test('saves, edits, removes and clears birthdays', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final repo = ContactsRepository(
      db,
      const PhoneContactsService(),
    );

    final id = await repo.addContact(
      const ContactInput(
        name: 'Rylee',
        birthday: Value('2000-11-26'),
      ),
    );

    expect(
      (await db.contactsDao.getById(id))!.birthday,
      '2000-11-26',
    );

    await repo.updateContact(
      id,
      const ContactInput(
        name: 'Rylee',
        birthday: Value('11-27'),
      ),
    );

    expect(
      (await db.contactsDao.getById(id))!.birthday,
      '11-27',
    );

    // Editing another field should not remove the birthday
    await repo.updateContact(
      id,
      const ContactInput(name: 'Updated name'),
    );

    expect(
      (await db.contactsDao.getById(id))!.birthday,
      '11-27',
    );

    await repo.updateContact(
      id,
      const ContactInput(
        name: 'Updated name',
        birthday: Value(null),
      ),
    );

    expect(
      (await db.contactsDao.getById(id))!.birthday,
      isNull,
    );

    await repo.updateContact(
      id,
      const ContactInput(
        name: 'Updated name',
        birthday: Value('11-27'),
      ),
    );

    await db.clearAllData();

    expect(await db.contactsDao.watchAll().first, isEmpty);
  });

  // Test 4: Birthday and reach-out reminders work together
  test('birthday and regular reminders coexist', () async {
    saved = [
      contact(1, birthday: '2000-11-26'),
      contact(2, birthday: '11-27'),
      contact(3),
    ];

    await scheduler().sync();

    final plan = notifications.scheduled.single;
    final birthdays = plan.where((r) => r.isBirthday).toList();

    expect(birthdays, hasLength(2));

    expect(birthdays[0].contactId, 1);
    expect(birthdays[0].birthdayAge, 26);
    expect(birthdays[0].fireAt, DateTime(2026, 11, 26, 9));

    expect(birthdays[1].contactId, 2);
    expect(birthdays[1].birthdayAge, isNull);
    expect(birthdays[1].fireAt, DateTime(2026, 11, 27, 9));

    expect(plan.any((r) => !r.isBirthday), isTrue);

    // Birthdays should not be included in reach-out reminder history
    expect(await preferences.loadPlan(), [
      for (final r in plan)
        if (!r.isBirthday && !r.isShort)
          (contactId: r.contactId, fireAt: r.fireAt),
    ]);
  });

  // Test 5: Birthday reminders are independent of contact reminders
  test('birthdays work when individual reach-out reminders are off', () async {
    saved = [
      contact(
        1,
        birthday: '11-26',
        notificationsEnabled: false,
      ),
    ];

    await scheduler().sync();

    final plan = notifications.scheduled.single;

    expect(plan, hasLength(1));
    expect(plan.single.isBirthday, isTrue);
  });

  // Test 6: Birthday notifications are scheduled annually
  test('schedules next birthday and updates the age', () async {
    saved = [
      contact(
        1,
        birthday: '2000-11-25',
        notificationsEnabled: false,
      ),
    ];

    await scheduler(DateTime(2026, 11, 25, 8)).sync();

    final first = notifications.scheduled.single.single;

    expect(first.fireAt, DateTime(2026, 11, 25, 9));
    expect(first.birthdayAge, 26);

    await scheduler(DateTime(2026, 11, 25, 12)).sync();

    final next = notifications.scheduled.last.single;

    expect(next.fireAt, DateTime(2027, 11, 25, 9));
    expect(next.birthdayAge, 27);
  });

  // Test 7: February 29 birthdays
  test('February 29 works in a non-leap year', () async {
    saved = [
      contact(
        1,
        birthday: '2000-02-29',
        notificationsEnabled: false,
      ),
    ];

    await scheduler(DateTime(2027, 2, 27, 6)).sync();

    final birthday = notifications.scheduled.single.single;

    expect(birthday.fireAt, DateTime(2027, 2, 28, 9));
    expect(birthday.birthdayAge, 27);
  });

  // Test 8: Editing and deleting birthdays updates the schedule
  test('birthday plans update when contacts change', () async {
    saved = [
      contact(1, birthday: '11-26'),
      contact(2, birthday: '11-27'),
    ];

    await scheduler().sync();

    saved = [
      contact(1, birthday: '12-03'),
      contact(2),
    ];

    await scheduler().sync();

    final birthdays = notifications.scheduled.last
        .where((r) => r.isBirthday)
        .toList();

    expect(birthdays, hasLength(1));
    expect(birthdays.single.fireAt, DateTime(2026, 12, 3, 9));

    saved = [contact(2)];

    await scheduler().sync();

    expect(
      notifications.scheduled.last.where((r) => r.isBirthday),
      isEmpty,
    );
  });

  // Test 9: Birthday notification switch
  test('turning birthdays off keeps regular reminders', () async {
    saved = [contact(1, birthday: '11-26')];

    await preferences.saveBirthdayEnabled(false);
    await scheduler().sync();

    expect(notifications.scheduled.single, isNotEmpty);

    expect(
      notifications.scheduled.single.every((r) => !r.isBirthday),
      isTrue,
    );

    await preferences.saveBirthdayEnabled(true);
    await scheduler().sync();

    expect(
      notifications.scheduled.last.any((r) => r.isBirthday),
      isTrue,
    );
  });

  // Test 10: Reach-out notification switch
  test('turning reach-out reminders off keeps birthdays', () async {
    saved = [contact(1, birthday: '11-26')];

    await preferences.savePushEnabled(false);
    await scheduler().sync();

    expect(notifications.scheduled.single, hasLength(1));
    expect(notifications.scheduled.single.single.isBirthday, isTrue);

    await preferences.savePushEnabled(true);
    await scheduler().sync();

    expect(
      notifications.scheduled.last.any((r) => !r.isBirthday),
      isTrue,
    );
  });

  // Test 11: Both notification switches are disabled
  test('turning both reminder types off schedules nothing', () async {
    saved = [contact(1, birthday: '11-26')];

    await preferences.savePushEnabled(false);
    await preferences.saveBirthdayEnabled(false);

    await scheduler().sync();

    expect(notifications.scheduled.single, isEmpty);
    expect(notifications.kept.single, isEmpty);
  });

  // Test 12: Existing notification preferences are respected
  test('existing users who disabled notifications keep birthdays off', () async {
    SharedPreferences.setMockInitialValues({
      'notifications.push_enabled': false,
    });

    expect(await preferences.loadPushEnabled(), isFalse);
    expect(await preferences.loadBirthdayEnabled(), isFalse);

    await preferences.savePushEnabled(true);

    expect(await preferences.loadPushEnabled(), isTrue);
    expect(await preferences.loadBirthdayEnabled(), isFalse);
  });

  // Test 13: Notification settings persist and reset correctly
  test('notification preferences are saved and cleared', () async {
    expect(await preferences.loadPushEnabled(), isTrue);
    expect(await preferences.loadBirthdayEnabled(), isTrue);

    await preferences.savePushEnabled(false);

    // Turning reach-out notifications off should not affect birthdays
    expect(await preferences.loadBirthdayEnabled(), isTrue);

    await preferences.saveBirthdayEnabled(false);

    final loaded = NotificationPreferences();

    expect(await loaded.loadPushEnabled(), isFalse);
    expect(await loaded.loadBirthdayEnabled(), isFalse);

    await loaded.clearAll();

    expect(await loaded.loadPushEnabled(), isTrue);
    expect(await loaded.loadBirthdayEnabled(), isTrue);
  });

  // Test 14: Notification capacity
  test('birthday and regular reminders share the pending limit', () async {
    notifications.limit = 10;

    saved = [
      for (var id = 1; id <= 20; id++)
        contact(id, birthday: '11-26'),
    ];

    await preferences.savePlan([
      (contactId: 1, fireAt: DateTime(2026, 11, 25, 5, 30)),
    ]);

    await scheduler().sync();

    final plan = notifications.scheduled.single;
    final retained = notifications.kept.single.length;

    expect(
      plan.length + retained + 1,
      lessThanOrEqualTo(notifications.limit),
    );

    expect(retained, 1);
    expect(plan.any((r) => r.isBirthday), isTrue);
    expect(plan.any((r) => !r.isBirthday), isTrue);
  });
}
