import 'dart:io';
import 'dart:typed_data';

import '../models/birthday.dart';

import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:path_provider/path_provider.dart';

// A record representing a contact from the phone's native contact list
typedef NativeContactRecord = ({
  String nativeContactId,
  String name,
  String? phoneNumber,
  String? birthday,
  String? photoUri,
});

// Service for accessing the phone's native contacts
class PhoneContactsService {
  const PhoneContactsService();

  Future<bool> requestPermission() async {
    final status = await FlutterContacts.permissions.request(
      PermissionType.read,
    );
    return status == PermissionStatus.granted ||
        status == PermissionStatus.limited;
  }

  Future<bool> hasPermission() =>
      FlutterContacts.permissions.has(PermissionType.read);

  // Reads contacts from the phone's native contact list and returns a list of NativeContactRecord
  Future<List<NativeContactRecord>> readContacts() async {
    final all = await FlutterContacts.getAll(
      properties: {ContactProperty.phone, ContactProperty.event},
    );

    final records = <NativeContactRecord>[];
    for (final c in all) {
      final id = c.id;
      final name = c.displayName?.trim() ?? '';
      if (id == null || id.isEmpty || name.isEmpty) {
        continue;
      }

      // Get the first phone number if available, otherwise null
      final phone = c.phones.isEmpty ? null : c.phones.first.number.trim();
      records.add((
        nativeContactId: id,
        name: name,
        phoneNumber: (phone == null || phone.isEmpty) ? null : phone,
        birthday: _readBirthday(c),
        photoUri: null,
      ));
    }
    return records;
  }

  // Small thumbnails for the import picker, keyed by native contact id.
  Future<Map<String, Uint8List>> readThumbnails() async {
    final all = await FlutterContacts.getAll(
      properties: {ContactProperty.photoThumbnail},
    );
    final thumbnails = <String, Uint8List>{};
    for (final c in all) {
      final id = c.id;
      final bytes = c.photo?.thumbnail;
      if (id == null || id.isEmpty || bytes == null || bytes.isEmpty) continue;
      thumbnails[id] = bytes;
    }
    return thumbnails;
  }

  // Reads the contact's photo from the phone and saves it as a file in the app's
  // documents directory. Returns the file path, or null if the contact has no photo.
  Future<String?> savePhotoFor(String nativeContactId) async {
    try {
      final full = await FlutterContacts.get(
        nativeContactId,
        properties: {ContactProperty.photoFullRes},
      );
      final bytes = full?.photo?.fullSize;
      if (bytes == null || bytes.isEmpty) return null;

      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory('${docs.path}/contact_photos');
      await dir.create(recursive: true);
      final safeId = nativeContactId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final file = File('${dir.path}/$safeId.jpg');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (_) {
      // A photo failure should never block importing the contact itself.
      return null;
    }
  }

  Future<Map<String, List<String>>> readPhoneNumbersByNativeId() async {
    if (!await hasPermission()) {
      return const {};
    }
    final all = await FlutterContacts.getAll(
      properties: {ContactProperty.phone},
    );
    final numbers = <String, List<String>>{};
    for (final c in all) {
      final id = c.id;
      if (id == null || id.isEmpty || c.phones.isEmpty) continue;
      numbers[id] = [for (final p in c.phones) p.number];
    }
    return numbers;
  }

  // Retrieves the first valid birthday from a native contact.
  String? _readBirthday(Contact contact) {
    for (final event in contact.events) {
      if (event.label.label == EventLabel.birthday &&
          Birthday.isValidMonthDay(event.month, event.day, year: event.year)) {
        return Birthday.fromMonthDay(event.month, event.day, year: event.year);
      }
    }
    return null;
  }

  // Retrieves a birthday for a previously imported contact.
  Future<String?> readBirthdayFor(String nativeContactId) async {
    if (!await requestPermission()) {
      return null;
    }

    final contact = await FlutterContacts.get(
      nativeContactId,
      properties: {ContactProperty.event},
    );

    return contact == null ? null : _readBirthday(contact);
  }
}
