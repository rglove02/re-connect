import 'package:flutter_contacts/flutter_contacts.dart';

typedef NativeContactRecord = ({
  String nativeContactId,
  String name,
  String? phoneNumber,
  String? photoUri,
});

class PhoneContactsService {
  const PhoneContactsService();

  Future<bool> requestPermission() =>
    FlutterContacts.requestPermission(readonly: true);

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
}