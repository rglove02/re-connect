import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.createRelationshipType('Gym buddies', 5);
    await db.updateRelationshipFrequency('Family', 60);
    await db.contactsDao.insertContact(
      ContactsCompanion.insert(
        name: 'Sam',
        relationshipLabel: const Value('Gym buddies'),
        reminderIntervalMinutes: const Value(2880),
      ),
    );
  });

  tearDown(() => db.close());

  Future<ContactEntity> sam() async =>
      (await db.contactsDao.watchAll().first).single;

  test('reset restores built-in frequencies and keeps created ones', () async {
    await db.resetRelationshipTypes(deleteCustom: false);

    expect(await db.loadRelationshipTypes(), {
      ...AppDatabase.defaultRelationshipDays,
      'Gym buddies': 5,
    });
    expect((await sam()).relationshipLabel, 'Gym buddies');
  });

  test('reset can delete created relationships but not contacts', () async {
    await db.resetRelationshipTypes(deleteCustom: true);

    expect(
      await db.loadRelationshipTypes(),
      AppDatabase.defaultRelationshipDays,
    );
    expect((await sam()).relationshipLabel, '');
    expect((await sam()).reminderIntervalMinutes, 2880);
  });
}
