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

  // Deletes all contacts from the database
  Future<void> upsertFromNative({
    required String nativeContactId,
    required String name,
    String? phoneNumber,
    String? photoUri,
  }) {
    return into(contacts).insert(
      ContactsCompanion.insert(
        name: name,
        phoneNumber: Value(phoneNumber),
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

  // Performs a transaction to upsert multiple contacts from native records
  Future<void> upsertManyFromNative(
    List<({String nativeContactId, String name, String? phoneNumber, String? photoUri})> items,
  ) {
    return transaction(() async {
      for (final i in items) {
        await upsertFromNative(
          nativeContactId: i.nativeContactId,
           name: i.name,
           phoneNumber: i.phoneNumber,
           photoUri: i.photoUri,
        );
      }
    });
  }
}