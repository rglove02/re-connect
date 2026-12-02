import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/database/app_database.dart';
import 'package:re_connect/models/interaction.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> addContact(String name) =>
    db.contactsDao.insertContact(ContactsCompanion.insert(name: name));

  Future<void> logAt(int contactId, DateTime when) =>
    db.interactionsDao.insertInteraction(
      InteractionsCompanion.insert(
        contactId: contactId,
        type: InteractionType.phoneCall,
        occurredAt: Value(when),
      ),
    );

  test('returns only the newest interaction per contact', () async {
    final mom = await addContact('Mom');
    final sam = await addContact('Sam');
    await addContact('Never logged');

    await logAt(mom, DateTime(2026, 11, 1));
    await logAt(mom, DateTime(2026, 11, 20));
    await logAt(sam, DateTime(2026, 10, 5));

    final latest = await db.interactionsDao.watchLatestPerContact().first;

    expect(latest, {
      mom: DateTime(2026, 11, 20),
      sam: DateTime(2026, 10, 5),
    });
  });

  test('counts only interactions since the cutoff', () async {
    final mom = await addContact('Mom');
    final sam = await addContact('Sam');
    await addContact('Never logged');

    await logAt(mom, DateTime(2026, 11, 1));
    await logAt(mom, DateTime(2026, 11, 20));
    await logAt(mom, DateTime(2026, 6, 1));
    await logAt(sam, DateTime(2026, 6, 1));

    final counts = await db.interactionsDao
      .watchCountsSince(DateTime(2026, 9, 1))
      .first;
    
    expect(counts, {mom: 2});
  });
}