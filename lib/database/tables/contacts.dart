import 'package:drift/drift.dart';
import '../contact_platform.dart';

@DataClassName('ContactEntity')
@TableIndex(name: 'idx_contacts_native_id', unique: true, columns: {#nativeContactId})
// Definition of the Contacts table in the database
class Contacts extends Table {

  @override
  String get tableName => 'contacts';

  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get phoneNumber => text().nullable()();
  TextColumn get birthday => text().nullable()();
  TextColumn get relationshipLabel => text().withDefault(const Constant(''))();

  IntColumn get reminderIntervalMinutes => integer()
    .withDefault(const Constant(20160))();

  // Null means the contact inherits the relationship tag's frequency.
  // A non-null value means the user explicitly set a custom frequency for this contact.
  IntColumn get reminderIntervalOverrideMinutes => integer().nullable()();

  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get nativeContactId => text().nullable()();
  TextColumn get photoUri => text().nullable()();

  TextColumn get countsAsContactPlatforms => text()
    .map(const PlatformSetConverter())
    .withDefault(const Constant(kAllPlatformsDefault))();

  BoolColumn get notificationsEnabled =>
    boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
}