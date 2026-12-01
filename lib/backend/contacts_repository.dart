import 'package:drift/drift.dart';
import 'package:re_connect/models/reminder_interval.dart';
import '../database/app_database.dart';
import 'phone_contacts_service.dart';

export '../database/app_database.dart' show ContactEntity;
export 'phone_contacts_service.dart' show NativeContactRecord;

// Input data for creating or updating a contact
class ContactInput {
  const ContactInput({
      required this.name,
      this.phoneNumber,
      this.relationshipLabel = '',
      this.notes = '',
      this.reminderIntervalMinutes = ReminderInterval.defaultMinutes,
      this.notificationsEnabled = true,
      this.hasCustomReminder = false,
  });

  final String name;
  final String? phoneNumber;
  final String relationshipLabel;
  final String notes;
  final int reminderIntervalMinutes;
  final bool notificationsEnabled;
  final bool hasCustomReminder;
}

// Repository for managing contacts in the database and interacting with the phone's contacts
class ContactsRepository {
  ContactsRepository(this._db, this._phone);

  final AppDatabase _db;
  final PhoneContactsService _phone;

  Stream<List<ContactEntity>> watchContacts() => _db.contactsDao.watchAll();
  // Add a new contact to the database
  Future<int> addContact(ContactInput input) {
    final name = _requireName(input.name);
    return _db.contactsDao.insertContact(
      ContactsCompanion.insert(
        name: name,
        phoneNumber: Value(_nullIfBlank(input.phoneNumber)),
        relationshipLabel: Value(input.relationshipLabel.trim()),
        notes: Value(input.notes.trim()),
        reminderIntervalMinutes: Value(input.reminderIntervalMinutes),
        hasCustomReminder: Value(input.hasCustomReminder),
        notificationsEnabled: Value(input.notificationsEnabled),
      )
    );
  }

  // Update an existing contact in the database
  Future<void> updateContact(int id, ContactInput input) {
    final name = _requireName(input.name);
    return _db.contactsDao.updateById(
      id,
      ContactsCompanion(
        name: Value(name),
        phoneNumber: Value(_nullIfBlank(input.phoneNumber)),
        relationshipLabel: Value(input.relationshipLabel.trim()),
        notes: Value(input.notes.trim()),
        reminderIntervalMinutes: Value(input.reminderIntervalMinutes),
        hasCustomReminder: Value(input.hasCustomReminder),
        notificationsEnabled: Value(input.notificationsEnabled)
      )
    );
  }


  Future<void> setReminderOverride(int contactId, int minutes) =>
    _db.contactsDao.setReminderOverride(contactId, minutes, overridden: true);

  Future<void> clearReminderOverride(int contactId) async {
    final contact = await _db.contactsDao.findById(contactId);
    final types = await _db.loadRelationshipTypes();
    final label = contact.relationshipLabel.trim().toLowerCase();
    final days = types.entries
        .firstWhere((e) => e.key.toLowerCase() == label,
            orElse: () => const MapEntry('', 14))
        .value;
    await _db.contactsDao.setReminderOverride(
      contactId,
      days * 1440,
      overridden: false,
    );
  }
  
  Future<void> deleteContact(int id) => _db.contactsDao.deleteContact(id);

  Future<void> setReminderOverride(int contactId, int minutes) async {
    await _db.contactsDao.updateById(contactId, ContactsCompanion(
      reminderIntervalMinutes: Value(minutes),
      hasCustomReminder: Value(true),   // ← this is the "override" flag
    ));
  }


  //asking permission and read the phone's contacts WITHOUT saving them.
  // Returns null if permission was denied
  Future<List<NativeContactRecord>?> loadPhoneContacts() async {
    final granted = await _phone.requestPermission();
    if (!granted) return null;
    return _phone.readContacts();
  }

  // Native ids of phone contacts that are already saved in the app.
  Future<Set<String>> importedNativeIds() => _db.contactsDao.importedNativeIds();

  //importing: save only the contacts the user selected. Returns how many were saved.
  Future<int> importSelected(List<NativeContactRecord> chosen) async {
    await _db.contactsDao.upsertManyFromNative(chosen);
    return chosen.length;
  }

  // Helper method to ensure the contact name is not empty
  String _requireName(String raw) {
    final name = raw.trim();
    if (name.isEmpty) {
      throw ArgumentError('Contact name cannot be empty');
    } 
    return name;
  }
  
  // Helper method to convert blank strings to null
  String? _nullIfBlank(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}