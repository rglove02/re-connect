import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/contacts.dart';

part 'contacts_dao.g.dart';

// Data Access Object (DAO) for the Contacts table
@DriftAccessor(tables: [Contacts])
class ContactsDao extends DatabaseAccessor<AppDatabase> with _$ContactsDaoMixin {
  ContactsDao(super.db);

  Stream<List<ContactEntity>> watchAll() =>
    (select(contacts)..orderBy([(c) => OrderingTerm.asc(c.name)])).watch();

  Stream<ContactEntity?> watchById(int id) =>
    (select(contacts)..where((c) => c.id.equals(id))).watchSingleOrNull();

  Future<ContactEntity?> getById(int id) =>
    (select(contacts)..where((c) => c.id.equals(id))).getSingleOrNull();

  Future<int> insertContact(ContactsCompanion entry) => 
    into(contacts).insert(entry);

  Future<bool> updateContact(ContactEntity entity) =>
    update(contacts).replace(entity);

  Future<int> updateById(int id, ContactsCompanion changes) =>
    (update(contacts)..where((c) => c.id.equals(id))).write(changes);

  Future<int> deleteContact(int id) =>
    (delete(contacts)..where((c) => c.id.equals(id))).go();

  // Phone-imported contacts that don't have a saved photo yet
  Future<List<ContactEntity>> importedWithoutPhoto() =>
    (select(contacts)
      ..where((c) => c.nativeContactId.isNotNull() & c.photoUri.isNull())).get();

  // Returns the native (phone) ids of every contact already saved from the phone
  Future<Set<String>> importedNativeIds() async {
    final rows = await (select(contacts)..where((c) => c.nativeContactId.isNotNull())).get();
    return {for (final r in rows) r.nativeContactId!};
  }

  // Inserts a contact from the phone, or updates it if its native id already exists
  Future<void> upsertFromNative({
    required String nativeContactId,
    required String name,
    String? phoneNumber,
    String? birthday,
    String? photoUri,
  }) {
    return into(contacts).insert(
      ContactsCompanion.insert(
        name: name,
        phoneNumber: Value(phoneNumber),
        birthday: Value(birthday),
        photoUri: Value(photoUri),
        nativeContactId: Value(nativeContactId),
      ),
      onConflict: DoUpdate(
        (_) => ContactsCompanion(
          name: Value(name),
          phoneNumber: Value(phoneNumber),
          photoUri: Value(photoUri),
        ),
        target: [contacts.nativeContactId],
      ),
    );
  }

  // Performs a transaction to upsert multiple contacts from native records.
  Future<void> upsertManyFromNative(
    List<({String nativeContactId, String name, String? phoneNumber, String? birthday,String? photoUri})> items,
  ) {
    return transaction(() async {
      for (final i in items) {
        await upsertFromNative(
          nativeContactId: i.nativeContactId,
          name: i.name,
          phoneNumber: i.phoneNumber,
          birthday: i.birthday,
          photoUri: i.photoUri,
        );
      }
    });
  }

  Future<void> applyTagFrequencyToContacts({
    required String relationshipLabel,
    required int newFrequencyMinutes,
  }) async {
    await transaction(() async {
      await (update(contacts)..where((c) => 
            c.relationshipLabel.equals(relationshipLabel) & 
            c.reminderIntervalOverrideMinutes.isNull()))
          .write(ContactsCompanion(
            reminderIntervalMinutes: Value(newFrequencyMinutes),
          ));
    });
  }

}