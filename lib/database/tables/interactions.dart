import 'package:drift/drift.dart';
import '../../models/interaction.dart';
import 'contacts.dart';

// Reads/writes an InteractionType as its stable storageKey text.
// Unknown keys (e.g. from a newer app version) fall back to a safe default.
class InteractionTypeConverter extends TypeConverter<InteractionType, String> {
  const InteractionTypeConverter();

  @override
  InteractionType fromSql(String fromDb) =>
      InteractionType.fromStorageKey(fromDb) ?? InteractionType.other;

  @override
  String toSql(InteractionType value) => value.storageKey;
}

class InteractionSourceConverter extends TypeConverter<InteractionSource, String> {
  const InteractionSourceConverter();

  @override
  InteractionSource fromSql(String fromDb) =>
    InteractionSource.fromStorageKey(fromDb) ?? InteractionSource.manual;

  @override
  String toSql(InteractionSource value) => value.storageKey;
}

@DataClassName('InteractionEntity')
@TableIndex(name: 'idx_interactions_contact_date', columns: {#contactId, #occurredAt})
// Definition of the Interactions table in the database
class Interactions extends Table {
  @override
  String get tableName => 'interactions';

  IntColumn get id => integer().autoIncrement()();

  IntColumn get contactId =>
      integer().references(Contacts, #id, onDelete: KeyAction.cascade)();

  TextColumn get type => text().map(const InteractionTypeConverter())();

  DateTimeColumn get occurredAt => dateTime().clientDefault(DateTime.now)();

  TextColumn get note => text().nullable()();

  TextColumn get source => text().map(const InteractionSourceConverter()).withDefault(const Constant('manual'))();

  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
}
