import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

// A record representing a contact from the phone's native contact list
typedef NativeContactRecord = ({
  String nativeContactId,
  String name,
  String? phoneNumber,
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
        photoUri: null,
      ));
    }
    return records;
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
}