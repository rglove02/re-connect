import 'dart:io';
import 'dart:typed_data';
import '../models/birthday.dart';

import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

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

  Future<bool> requestPermission() =>
    FlutterContacts.requestPermission(readonly: true);
  // Reads contacts from the phone's native contact list and returns a list of NativeContactRecord
  Future<List<NativeContactRecord>> readContacts() async {
    final all = await FlutterContacts.getContacts(
      withProperties: true,
      withThumbnail: false,
      withPhoto: false
    );

    final records = <NativeContactRecord>[];
    for (final c in all) {
      final name = c.displayName.trim();
      if (name.isEmpty) {
        continue;
      }
      
      // Get the first phone number if available, otherwise null
      final phone = c.phones.isEmpty ? null : c.phones.first.number.trim();
      records.add((
        nativeContactId: c.id,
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
    final all = await FlutterContacts.getContacts(
      withProperties: false,
      withThumbnail: true,
      withPhoto: false,
    );
    return {
      for (final c in all)
        if (c.thumbnail != null && c.thumbnail!.isNotEmpty) c.id: c.thumbnail!,
    };
  }

  // Reads the contact's photo from the phone and saves it as a file in the app's
  // documents directory. Returns the file path, or null if the contact has no photo.
  Future<String?> savePhotoFor(String nativeContactId) async {
    try {
      final full = await FlutterContacts.getContact(
        nativeContactId,
        withProperties: false,
        withPhoto: true,
      );
      final bytes = full?.photo;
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

  Future<bool> hasPermission() => Permission.contacts.isGranted;

  Future<Map<String, List<String>>> readPhoneNumbersByNativeId() async {
    if (!await hasPermission()) {
      return const {};
    }
    final all = await FlutterContacts.getContacts(
      withProperties: true,
      withThumbnail: false,
      withPhoto: false,
    );
    return {
      for (final c in all)
        if (c.phones.isNotEmpty) c.id: [for (final p in c.phones) p.number]
    };
  }

  // Retrieves the first valid birthday from a native contact.
  String? _readBirthday(Contact contact) {
    for (final event in contact.events) {
      if (event.label == EventLabel.birthday &&
          Birthday.isValidMonthDay(
            event.month,
            event.day,
            year: event.year,
          )) {
        return Birthday.fromMonthDay(
          event.month,
          event.day,
          year: event.year,
        );
      }
    }
    return null;
  }

  // Retrieves a birthday for a previously imported contact.
  Future<String?> readBirthdayFor(String nativeContactId) async {
    if (!await requestPermission()) {
      return null;
    }

    final contact = await FlutterContacts.getContact(
      nativeContactId,
      withProperties: true,
      withPhoto: false,
    );

    return contact == null ? null : _readBirthday(contact);
  }
}