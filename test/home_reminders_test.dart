import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/database/app_database.dart';
import 'package:re_connect/frontend/home_page/home_reminders.dart';
import 'package:re_connect/models/reminder.dart';

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> add(String name, {bool notifications = true}) =>
      db.contactsDao.insertContact(
        ContactsCompanion.insert(
          name: name,
          notificationsEnabled: Value(notifications),
        ),
      );

  test('caps at 7, soonest due first, skips notifications-off', () async {
    final ids = <int>[];
    for (var i = 0; i < 9; i++) {
      ids.add(await add('Person $i'));
    }
    await add('Muted', notifications: false);
    final contacts = await db.contactsDao.watchAll().first;

    // Person 0 was contacted most recently, so it is due last.
    final now = DateTime.now();
    final lastDates = {
      for (var i = 0; i < ids.length; i++)
        ids[i]: now.subtract(Duration(days: 9 - i)),
    };

    final reminders = buildReachOutReminders(contacts, lastDates: lastDates);

    expect(reminders, hasLength(7));
    expect(reminders.every((r) => r.type == ReminderType.reachOut), isTrue);
    expect(reminders.any((r) => r.contactName == 'Muted'), isFalse);
    expect(reminders.first.contactName, 'Person 0');
    for (var i = 1; i < reminders.length; i++) {
      expect(
        reminders[i].date.isBefore(reminders[i - 1].date),
        isFalse,
      );
    }
  });
}
