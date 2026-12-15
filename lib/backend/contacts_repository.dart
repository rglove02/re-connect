import 'package:drift/drift.dart';
import 'package:re_connect/models/reminder_interval.dart';
import 'package:re_connect/models/birthday.dart';
import '../database/app_database.dart';
import 'phone_contacts_service.dart';

export '../database/app_database.dart' show ContactEntity;
export 'phone_contacts_service.dart' show NativeContactRecord;

// Input data for creating or updating a contact
class ContactInput {
  const ContactInput({
      required this.name,
      this.phoneNumber,
      this.birthday = const Value.absent(),
      this.relationshipLabel = '',
      this.notes = '',
      this.reminderIntervalMinutes = ReminderInterval.defaultMinutes,
      this.reminderIntervalOverrideMinutes, 
      this.notificationsEnabled = true,
  });

  final String name;
  final String? phoneNumber;
  final Value<String?> birthday;
  final String relationshipLabel;
  final String notes;
  final int reminderIntervalMinutes;
  final int? reminderIntervalOverrideMinutes;
  final bool notificationsEnabled;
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
        birthday: _validateBirthday(input.birthday),
        relationshipLabel: Value(input.relationshipLabel.trim()),
        notes: Value(input.notes.trim()),
        reminderIntervalMinutes: Value(input.reminderIntervalMinutes),
        reminderIntervalOverrideMinutes: Value(input.reminderIntervalOverrideMinutes),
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
        birthday: _validateBirthday(input.birthday),
        relationshipLabel: Value(input.relationshipLabel.trim()),
        notes: Value(input.notes.trim()),
        reminderIntervalMinutes: Value(input.reminderIntervalMinutes),
        reminderIntervalOverrideMinutes: Value(input.reminderIntervalOverrideMinutes),
        notificationsEnabled: Value(input.notificationsEnabled)
      )
    );
  }

  Future<void> deleteContact(int id) => _db.contactsDao.deleteContact(id);

  //asking permission and read the phone's contacts WITHOUT saving them.
  // Returns null if permission was denied
  Future<List<NativeContactRecord>?> loadPhoneContacts() async {
    final granted = await _phone.requestPermission();
    if (!granted) return null;
    await _backfillPhotos();
    return _phone.readContacts();
  }

  // Thumbnails for the import picker, keyed by native contact id.
  Future<Map<String, Uint8List>> loadThumbnails() async {
    try {
      return await _phone.readThumbnails();
    } catch (_) {
      return const {};
    }
  }

  // Fetches photos for contacts imported before photo support existed.
  Future<void> _backfillPhotos() async {
    final missing = await _db.contactsDao.importedWithoutPhoto();
    for (final c in missing) {
      final photo = await _phone.savePhotoFor(c.nativeContactId!);
      if (photo != null) {
        await _db.contactsDao.updateById(
          c.id,
          ContactsCompanion(photoUri: Value(photo)),
        );
      }
    }
  }

  // Native ids of phone contacts that are already saved in the app.
  Future<Set<String>> importedNativeIds() => _db.contactsDao.importedNativeIds();

  //importing: save only the contacts the user selected. Returns how many were saved.
  Future<int> importSelected(List<NativeContactRecord> chosen) async {
    final withPhotos = <NativeContactRecord>[];
    for (final c in chosen) {
      final photo = await _phone.savePhotoFor(c.nativeContactId);
      withPhotos.add((
        nativeContactId: c.nativeContactId,
        name: c.name,
        phoneNumber: c.phoneNumber,
        birthday: c.birthday,
        photoUri: photo,
      ));
    }
    await _db.contactsDao.upsertManyFromNative(withPhotos);
    return chosen.length;
  }

  // Validate birthdays before saving them to the database
  Value<String?> _validateBirthday(Value<String?> birthday) {
    if (!birthday.present) {
      return birthday;
    }

    final value = birthday.value;

    if (value != null && !Birthday.isValid(value)) {
      throw ArgumentError('Birthday must be a valid MM-DD or YYYY-MM-DD value');
    }

    return birthday;
  }

  Future<String?> loadBirthdayFromPhone(String nativeContactId) =>
    _phone.readBirthdayFor(nativeContactId);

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