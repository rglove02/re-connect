import 'package:drift/drift.dart';
import 'package:re_connect/database/tables/contacts.dart';
import '../database/app_database.dart';
import 'phone_contacts_service.dart';

export '../database/app_database.dart' show ContactEntity;

class ContactInput {
  const ContactInput({
      required this.name,
      this.phoneNumber,
      this.relationshipLabel = '',
      this.notes = '',
      this.reminderFrequencyDays = 14,
      this.notificationsEnabled = true,
  });

  final String name;
  final String? phoneNumber;
  final String relationshipLabel;
  final String notes;
  final int reminderFrequencyDays;
  final bool notificationsEnabled;
}

class PhoneImportResult {
  const PhoneImportResult.success(this.count) : permissionDenied = false;
  const PhoneImportResult.denied() : count = 0, permissionDenied = true;

  final int count;
  final bool permissionDenied;
}

class ContactsRepository {
  ContactsRepository(this._db, this._phone);

  final AppDatabase _db;
  final PhoneContactsService _phone;

  Stream<List<ContactEntity>> watchContacts() => _db.contactsDao.watchAll();

  Future<int> addContact(ContactInput input) {
    final name = _requireName(input.name);
    return _db.contactsDao.insertContact(
      ContactsCompanion.insert(
        name: name,
        phoneNumber: Value(_nullIfBlank(input.phoneNumber)),
        relationshipLabel: Value(input.relationshipLabel.trim()),
        notes: Value(input.notes.trim()),
        reminderFrequencyDays: Value(input.reminderFrequencyDays),
        notificationsEnabled: Value(input.notificationsEnabled),
      )
    );
  }

  Future<void> updateContact(int id, ContactInput input) {
    final name = _requireName(input.name);
    return _db.contactsDao.updateById(
      id,
      ContactsCompanion(
        name: Value(name),
        phoneNumber: Value(_nullIfBlank(input.phoneNumber)),
        relationshipLabel: Value(input.relationshipLabel.trim()),
        notes: Value(input.notes.trim()),
        reminderFrequencyDays: Value(input.reminderFrequencyDays),
        notificationsEnabled: Value(input.notificationsEnabled)
      )
    );
  }

  Future<void> deleteContact(int id) => _db.contactsDao.deleteContact(id);

  Future<PhoneImportResult> importFromPhone() async {
    final granted = await _phone.requestPermission();
    if (!granted) {
      return const PhoneImportResult.denied();
    }
    
    final records = await _phone.readContacts();
    await _db.contactsDao.upsertManyFromNative(records);
    return PhoneImportResult.success(records.length);
  }

  String _requireName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) {
      throw ArgumentError('Contact name cannot be empty');
    } 
    return name;
  }

  String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}