// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ContactsTable extends Contacts
    with TableInfo<$ContactsTable, ContactEntity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _relationshipLabelMeta = const VerificationMeta(
    'relationshipLabel',
  );
  @override
  late final GeneratedColumn<String> relationshipLabel =
      GeneratedColumn<String>(
        'relationship_label',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _reminderFrequencyDaysMeta =
      const VerificationMeta('reminderFrequencyDays');
  @override
  late final GeneratedColumn<int> reminderFrequencyDays = GeneratedColumn<int>(
    'reminder_frequency_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(14),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _nativeContactIdMeta = const VerificationMeta(
    'nativeContactId',
  );
  @override
  late final GeneratedColumn<String> nativeContactId = GeneratedColumn<String>(
    'native_contact_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoUriMeta = const VerificationMeta(
    'photoUri',
  );
  @override
  late final GeneratedColumn<String> photoUri = GeneratedColumn<String>(
    'photo_uri',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<ContactPlatform>, String>
  countsAsContactPlatforms =
      GeneratedColumn<String>(
        'counts_as_contact_platforms',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(kAllPlatformsDefault),
      ).withConverter<Set<ContactPlatform>>(
        $ContactsTable.$convertercountsAsContactPlatforms,
      );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    phoneNumber,
    relationshipLabel,
    reminderFrequencyDays,
    notes,
    nativeContactId,
    photoUri,
    countsAsContactPlatforms,
    notificationsEnabled,
    createdAt,
  ];

  // Returns the aliased name of the table, or the actual table name if no alias is set.
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContactEntity> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    }
    if (data.containsKey('relationship_label')) {
      context.handle(
        _relationshipLabelMeta,
        relationshipLabel.isAcceptableOrUnknown(
          data['relationship_label']!,
          _relationshipLabelMeta,
        ),
      );
    }
    if (data.containsKey('reminder_frequency_days')) {
      context.handle(
        _reminderFrequencyDaysMeta,
        reminderFrequencyDays.isAcceptableOrUnknown(
          data['reminder_frequency_days']!,
          _reminderFrequencyDaysMeta,
        ),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('native_contact_id')) {
      context.handle(
        _nativeContactIdMeta,
        nativeContactId.isAcceptableOrUnknown(
          data['native_contact_id']!,
          _nativeContactIdMeta,
        ),
      );
    }
    if (data.containsKey('photo_uri')) {
      context.handle(
        _photoUriMeta,
        photoUri.isAcceptableOrUnknown(data['photo_uri']!, _photoUriMeta),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  // Maps a row from the database to a ContactEntity object.
  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContactEntity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactEntity(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      ),
      relationshipLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relationship_label'],
      )!,
      reminderFrequencyDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_frequency_days'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      nativeContactId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}native_contact_id'],
      ),
      photoUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_uri'],
      ),
      countsAsContactPlatforms: $ContactsTable
          .$convertercountsAsContactPlatforms
          .fromSql(
            attachedDatabase.typeMapping.read(
              DriftSqlType.string,
              data['${effectivePrefix}counts_as_contact_platforms'],
            )!,
          ),
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ContactsTable createAlias(String alias) {
    return $ContactsTable(attachedDatabase, alias);
  }

  static TypeConverter<Set<ContactPlatform>, String>
  $convertercountsAsContactPlatforms = const PlatformSetConverter();
}

// Mixin for the ContactsDao to provide access to the Contacts table and its methods.
class ContactEntity extends DataClass implements Insertable<ContactEntity> {
  final int id;
  final String name;
  final String? phoneNumber;
  final String relationshipLabel;
  final int reminderFrequencyDays;
  final String notes;
  final String? nativeContactId;
  final String? photoUri;
  final Set<ContactPlatform> countsAsContactPlatforms;
  final bool notificationsEnabled;
  final DateTime createdAt;
  const ContactEntity({
    required this.id,
    required this.name,
    this.phoneNumber,
    required this.relationshipLabel,
    required this.reminderFrequencyDays,
    required this.notes,
    this.nativeContactId,
    this.photoUri,
    required this.countsAsContactPlatforms,
    required this.notificationsEnabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    map['relationship_label'] = Variable<String>(relationshipLabel);
    map['reminder_frequency_days'] = Variable<int>(reminderFrequencyDays);
    map['notes'] = Variable<String>(notes);
    if (!nullToAbsent || nativeContactId != null) {
      map['native_contact_id'] = Variable<String>(nativeContactId);
    }
    if (!nullToAbsent || photoUri != null) {
      map['photo_uri'] = Variable<String>(photoUri);
    }
    {
      map['counts_as_contact_platforms'] = Variable<String>(
        $ContactsTable.$convertercountsAsContactPlatforms.toSql(
          countsAsContactPlatforms,
        ),
      );
    }
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ContactsCompanion toCompanion(bool nullToAbsent) {
    return ContactsCompanion(
      id: Value(id),
      name: Value(name),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      relationshipLabel: Value(relationshipLabel),
      reminderFrequencyDays: Value(reminderFrequencyDays),
      notes: Value(notes),
      nativeContactId: nativeContactId == null && nullToAbsent
          ? const Value.absent()
          : Value(nativeContactId),
      photoUri: photoUri == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUri),
      countsAsContactPlatforms: Value(countsAsContactPlatforms),
      notificationsEnabled: Value(notificationsEnabled),
      createdAt: Value(createdAt),
    );
  }

  factory ContactEntity.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactEntity(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phoneNumber: serializer.fromJson<String?>(json['phoneNumber']),
      relationshipLabel: serializer.fromJson<String>(json['relationshipLabel']),
      reminderFrequencyDays: serializer.fromJson<int>(
        json['reminderFrequencyDays'],
      ),
      notes: serializer.fromJson<String>(json['notes']),
      nativeContactId: serializer.fromJson<String?>(json['nativeContactId']),
      photoUri: serializer.fromJson<String?>(json['photoUri']),
      countsAsContactPlatforms: serializer.fromJson<Set<ContactPlatform>>(
        json['countsAsContactPlatforms'],
      ),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'phoneNumber': serializer.toJson<String?>(phoneNumber),
      'relationshipLabel': serializer.toJson<String>(relationshipLabel),
      'reminderFrequencyDays': serializer.toJson<int>(reminderFrequencyDays),
      'notes': serializer.toJson<String>(notes),
      'nativeContactId': serializer.toJson<String?>(nativeContactId),
      'photoUri': serializer.toJson<String?>(photoUri),
      'countsAsContactPlatforms': serializer.toJson<Set<ContactPlatform>>(
        countsAsContactPlatforms,
      ),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ContactEntity copyWith({
    int? id,
    String? name,
    Value<String?> phoneNumber = const Value.absent(),
    String? relationshipLabel,
    int? reminderFrequencyDays,
    String? notes,
    Value<String?> nativeContactId = const Value.absent(),
    Value<String?> photoUri = const Value.absent(),
    Set<ContactPlatform>? countsAsContactPlatforms,
    bool? notificationsEnabled,
    DateTime? createdAt,
  }) => ContactEntity(
    id: id ?? this.id,
    name: name ?? this.name,
    phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
    relationshipLabel: relationshipLabel ?? this.relationshipLabel,
    reminderFrequencyDays: reminderFrequencyDays ?? this.reminderFrequencyDays,
    notes: notes ?? this.notes,
    nativeContactId: nativeContactId.present
        ? nativeContactId.value
        : this.nativeContactId,
    photoUri: photoUri.present ? photoUri.value : this.photoUri,
    countsAsContactPlatforms:
        countsAsContactPlatforms ?? this.countsAsContactPlatforms,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    createdAt: createdAt ?? this.createdAt,
  );
  ContactEntity copyWithCompanion(ContactsCompanion data) {
    return ContactEntity(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
      relationshipLabel: data.relationshipLabel.present
          ? data.relationshipLabel.value
          : this.relationshipLabel,
      reminderFrequencyDays: data.reminderFrequencyDays.present
          ? data.reminderFrequencyDays.value
          : this.reminderFrequencyDays,
      notes: data.notes.present ? data.notes.value : this.notes,
      nativeContactId: data.nativeContactId.present
          ? data.nativeContactId.value
          : this.nativeContactId,
      photoUri: data.photoUri.present ? data.photoUri.value : this.photoUri,
      countsAsContactPlatforms: data.countsAsContactPlatforms.present
          ? data.countsAsContactPlatforms.value
          : this.countsAsContactPlatforms,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactEntity(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('relationshipLabel: $relationshipLabel, ')
          ..write('reminderFrequencyDays: $reminderFrequencyDays, ')
          ..write('notes: $notes, ')
          ..write('nativeContactId: $nativeContactId, ')
          ..write('photoUri: $photoUri, ')
          ..write('countsAsContactPlatforms: $countsAsContactPlatforms, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    phoneNumber,
    relationshipLabel,
    reminderFrequencyDays,
    notes,
    nativeContactId,
    photoUri,
    countsAsContactPlatforms,
    notificationsEnabled,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactEntity &&
          other.id == this.id &&
          other.name == this.name &&
          other.phoneNumber == this.phoneNumber &&
          other.relationshipLabel == this.relationshipLabel &&
          other.reminderFrequencyDays == this.reminderFrequencyDays &&
          other.notes == this.notes &&
          other.nativeContactId == this.nativeContactId &&
          other.photoUri == this.photoUri &&
          other.countsAsContactPlatforms == this.countsAsContactPlatforms &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.createdAt == this.createdAt);
}

class ContactsCompanion extends UpdateCompanion<ContactEntity> {
  final Value<int> id;
  final Value<String> name;
  final Value<String?> phoneNumber;
  final Value<String> relationshipLabel;
  final Value<int> reminderFrequencyDays;
  final Value<String> notes;
  final Value<String?> nativeContactId;
  final Value<String?> photoUri;
  final Value<Set<ContactPlatform>> countsAsContactPlatforms;
  final Value<bool> notificationsEnabled;
  final Value<DateTime> createdAt;
  const ContactsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.relationshipLabel = const Value.absent(),
    this.reminderFrequencyDays = const Value.absent(),
    this.notes = const Value.absent(),
    this.nativeContactId = const Value.absent(),
    this.photoUri = const Value.absent(),
    this.countsAsContactPlatforms = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ContactsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.phoneNumber = const Value.absent(),
    this.relationshipLabel = const Value.absent(),
    this.reminderFrequencyDays = const Value.absent(),
    this.notes = const Value.absent(),
    this.nativeContactId = const Value.absent(),
    this.photoUri = const Value.absent(),
    this.countsAsContactPlatforms = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ContactEntity> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? phoneNumber,
    Expression<String>? relationshipLabel,
    Expression<int>? reminderFrequencyDays,
    Expression<String>? notes,
    Expression<String>? nativeContactId,
    Expression<String>? photoUri,
    Expression<String>? countsAsContactPlatforms,
    Expression<bool>? notificationsEnabled,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (relationshipLabel != null) 'relationship_label': relationshipLabel,
      if (reminderFrequencyDays != null)
        'reminder_frequency_days': reminderFrequencyDays,
      if (notes != null) 'notes': notes,
      if (nativeContactId != null) 'native_contact_id': nativeContactId,
      if (photoUri != null) 'photo_uri': photoUri,
      if (countsAsContactPlatforms != null)
        'counts_as_contact_platforms': countsAsContactPlatforms,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ContactsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String?>? phoneNumber,
    Value<String>? relationshipLabel,
    Value<int>? reminderFrequencyDays,
    Value<String>? notes,
    Value<String?>? nativeContactId,
    Value<String?>? photoUri,
    Value<Set<ContactPlatform>>? countsAsContactPlatforms,
    Value<bool>? notificationsEnabled,
    Value<DateTime>? createdAt,
  }) {
    return ContactsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      relationshipLabel: relationshipLabel ?? this.relationshipLabel,
      reminderFrequencyDays:
          reminderFrequencyDays ?? this.reminderFrequencyDays,
      notes: notes ?? this.notes,
      nativeContactId: nativeContactId ?? this.nativeContactId,
      photoUri: photoUri ?? this.photoUri,
      countsAsContactPlatforms:
          countsAsContactPlatforms ?? this.countsAsContactPlatforms,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (relationshipLabel.present) {
      map['relationship_label'] = Variable<String>(relationshipLabel.value);
    }
    if (reminderFrequencyDays.present) {
      map['reminder_frequency_days'] = Variable<int>(
        reminderFrequencyDays.value,
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (nativeContactId.present) {
      map['native_contact_id'] = Variable<String>(nativeContactId.value);
    }
    if (photoUri.present) {
      map['photo_uri'] = Variable<String>(photoUri.value);
    }
    if (countsAsContactPlatforms.present) {
      map['counts_as_contact_platforms'] = Variable<String>(
        $ContactsTable.$convertercountsAsContactPlatforms.toSql(
          countsAsContactPlatforms.value,
        ),
      );
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('relationshipLabel: $relationshipLabel, ')
          ..write('reminderFrequencyDays: $reminderFrequencyDays, ')
          ..write('notes: $notes, ')
          ..write('nativeContactId: $nativeContactId, ')
          ..write('photoUri: $photoUri, ')
          ..write('countsAsContactPlatforms: $countsAsContactPlatforms, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ContactsTable contacts = $ContactsTable(this);
  late final Index idxContactsNativeId = Index(
    'idx_contacts_native_id',
    'CREATE UNIQUE INDEX idx_contacts_native_id ON contacts (native_contact_id)',
  );
  late final ContactsDao contactsDao = ContactsDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    contacts,
    idxContactsNativeId,
  ];
}

typedef $$ContactsTableCreateCompanionBuilder = ContactsCompanion Function({
  Value<int> id,
  required String name,
  Value<String?> phoneNumber,
  Value<String> relationshipLabel,
  Value<int> reminderFrequencyDays,
  Value<String> notes,
  Value<String?> nativeContactId,
  Value<String?> photoUri,
  Value<Set<ContactPlatform>> countsAsContactPlatforms,
  Value<bool> notificationsEnabled,
  Value<DateTime> createdAt,
});
typedef $$ContactsTableUpdateCompanionBuilder = ContactsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String?> phoneNumber,
  Value<String> relationshipLabel,
  Value<int> reminderFrequencyDays,
  Value<String> notes,
  Value<String?> nativeContactId,
  Value<String?> photoUri,
  Value<Set<ContactPlatform>> countsAsContactPlatforms,
  Value<bool> notificationsEnabled,
  Value<DateTime> createdAt,
});

class $$ContactsTableFilterComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relationshipLabel => $composableBuilder(
    column: $table.relationshipLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nativeContactId => $composableBuilder(
    column: $table.nativeContactId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUri => $composableBuilder(
    column: $table.photoUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Set<ContactPlatform>,
    Set<ContactPlatform>,
    String
  >
  get countsAsContactPlatforms => $composableBuilder(
    column: $table.countsAsContactPlatforms,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relationshipLabel => $composableBuilder(
    column: $table.relationshipLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nativeContactId => $composableBuilder(
    column: $table.nativeContactId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUri => $composableBuilder(
    column: $table.photoUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get countsAsContactPlatforms => $composableBuilder(
    column: $table.countsAsContactPlatforms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get relationshipLabel => $composableBuilder(
    column: $table.relationshipLabel,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderFrequencyDays => $composableBuilder(
    column: $table.reminderFrequencyDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get nativeContactId => $composableBuilder(
    column: $table.nativeContactId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get photoUri =>
      $composableBuilder(column: $table.photoUri, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<ContactPlatform>, String>
  get countsAsContactPlatforms => $composableBuilder(
    column: $table.countsAsContactPlatforms,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ContactsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ContactsTable,
          ContactEntity,
          $$ContactsTableFilterComposer,
          $$ContactsTableOrderingComposer,
          $$ContactsTableAnnotationComposer,
          $$ContactsTableCreateCompanionBuilder,
          $$ContactsTableUpdateCompanionBuilder,
          (
            ContactEntity,
            BaseReferences<_$AppDatabase, $ContactsTable, ContactEntity>,
          ),
          ContactEntity,
          PrefetchHooks Function()
        > {
  $$ContactsTableTableManager(_$AppDatabase db, $ContactsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phoneNumber = const Value.absent(),
                Value<String> relationshipLabel = const Value.absent(),
                Value<int> reminderFrequencyDays = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> nativeContactId = const Value.absent(),
                Value<String?> photoUri = const Value.absent(),
                Value<Set<ContactPlatform>> countsAsContactPlatforms =
                    const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ContactsCompanion(
                id: id,
                name: name,
                phoneNumber: phoneNumber,
                relationshipLabel: relationshipLabel,
                reminderFrequencyDays: reminderFrequencyDays,
                notes: notes,
                nativeContactId: nativeContactId,
                photoUri: photoUri,
                countsAsContactPlatforms: countsAsContactPlatforms,
                notificationsEnabled: notificationsEnabled,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<String?> phoneNumber = const Value.absent(),
                Value<String> relationshipLabel = const Value.absent(),
                Value<int> reminderFrequencyDays = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<String?> nativeContactId = const Value.absent(),
                Value<String?> photoUri = const Value.absent(),
                Value<Set<ContactPlatform>> countsAsContactPlatforms =
                    const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ContactsCompanion.insert(
                id: id,
                name: name,
                phoneNumber: phoneNumber,
                relationshipLabel: relationshipLabel,
                reminderFrequencyDays: reminderFrequencyDays,
                notes: notes,
                nativeContactId: nativeContactId,
                photoUri: photoUri,
                countsAsContactPlatforms: countsAsContactPlatforms,
                notificationsEnabled: notificationsEnabled,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactsTable, ContactEntity>(table),
                  BaseReferences<_$AppDatabase, $ContactsTable, ContactEntity>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ContactsTable,
      ContactEntity,
      $$ContactsTableFilterComposer,
      $$ContactsTableOrderingComposer,
      $$ContactsTableAnnotationComposer,
      $$ContactsTableCreateCompanionBuilder,
      $$ContactsTableUpdateCompanionBuilder,
      (
        ContactEntity,
        BaseReferences<_$AppDatabase, $ContactsTable, ContactEntity>,
      ),
      ContactEntity,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ContactsTableTableManager get contacts =>
      $$ContactsTableTableManager(_db, _db.contacts);
}
