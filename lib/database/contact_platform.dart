import 'package:drift/drift.dart';

// Enum representing different contact platforms
enum ContactPlatform {
  call('call'),
  sms('sms'),
  other('other');

  const ContactPlatform(this.storageKey);
  final String storageKey;

  static ContactPlatform? fromStorageKey(String key) {
    for (final p in values) {
      if (p.storageKey == key) {
        return p;
      }
    }
    return null;
  }
}

// this class is for reading and writing the contact platforms from SQL to the comma separated string we use
// in the enum. This way, the app can use the enum to find out where a contact's platform is from and the database can too
class PlatformSetConverter extends TypeConverter<Set<ContactPlatform>, String> {
  const PlatformSetConverter();

  @override
  Set<ContactPlatform> fromSql(String fromDb) => fromDb
    .split(",")
    .map((s) => s.trim())
    .where((s) => s.isNotEmpty)
    .map(ContactPlatform.fromStorageKey)
    .whereType<ContactPlatform>()
    .toSet();

  @override
  String toSql(Set<ContactPlatform> value) =>
    (value.map((p) => p.storageKey).toList()..sort()).join(',');
}

const kAllPlatformsDefault = 'call,sms,other';