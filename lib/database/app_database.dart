import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import '../models/interaction.dart';
import 'contact_platform.dart';
import 'daos/contacts_dao.dart';
import 'daos/interactions_dao.dart';
import 'tables/contacts.dart';
import 'tables/interactions.dart';

part 'app_database.g.dart';

// Main database class for the application
@DriftDatabase(
  tables: [Contacts, Interactions],
  daos: [ContactsDao, InteractionsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 're_connect'));

  @override
  int get schemaVersion => 6;

  // Built-in relationships and their starting reminder frequencies, in days.
  static const defaultRelationshipDays = {
    'Family': 7,
    'Friend': 14,
    'Acquaintance': 30,
    'Colleague': 14,
  };

  // Independent relationship types, including types with no contacts.
  Future<void> _createRelationshipTypes() async {
    await customStatement('CREATE TABLE IF NOT EXISTS relationship_types (name TEXT PRIMARY KEY COLLATE NOCASE, days INTEGER NOT NULL CHECK(days > 0))');
    for (final entry in defaultRelationshipDays.entries) {
      await customStatement('INSERT OR IGNORE INTO relationship_types VALUES (?, ?)', [entry.key, entry.value]);
    }
    await customStatement("INSERT OR IGNORE INTO relationship_types SELECT trim(relationship_label), 14 FROM contacts WHERE trim(relationship_label) <> ''");
  }

  Future<Map<String, int>> loadRelationshipTypes() async {
    final rows = await customSelect('SELECT name, days FROM relationship_types ORDER BY name COLLATE NOCASE').get();
    return {for (final row in rows) row.read<String>('name'): row.read<int>('days')};
  }

  Future<void> createRelationshipType(String name, int days) =>
      customStatement('INSERT OR IGNORE INTO relationship_types VALUES (?, ?)', [name.trim(), days]);

  // Future<void> updateRelationshipFrequency(String name, int days) =>
  //     customStatement('UPDATE relationship_types SET days = ? WHERE name = ? COLLATE NOCASE', [days, name]);

  Future<void> updateRelationshipFrequency(String name, int days) async {
    await transaction(() async {
      await customStatement(
        'UPDATE relationship_types SET days = ? WHERE name = ? COLLATE NOCASE',
        [days, name],
      );
      // Propagate to contacts that are still inheriting this relationship.
      await (update(contacts)
            ..where((c) =>
                c.relationshipLabel.lower().trim().equals(name.trim().toLowerCase()) &
                c.hasCustomReminder.equals(false)))
          .write(ContactsCompanion(
            reminderIntervalMinutes: Value(days * 1440),
          ));
    });
  }


  // Deletes a custom relationship and removes it from assigned contacts
  Future<void> deleteRelationshipType(String name) async {
    const defaultTypes = [
      'family',
      'friend',
      'acquaintance',
      'colleague',
    ];

    // Prevents default relationships from being deleted
    if (defaultTypes.contains(name.trim().toLowerCase())) {
      return;
    }

    await transaction(() async {
      // Removes the relationship from contacts without deleting them
      await (update(contacts)
            ..where((contact) =>
                contact.relationshipLabel.lower().trim().equals(
                  name.trim().toLowerCase(),
                )))
          .write(
        const ContactsCompanion(
          relationshipLabel: Value(''),
        ),
      );

      // Deletes the saved relationship type
      await customStatement(
        'DELETE FROM relationship_types WHERE name = ? COLLATE NOCASE',
        [name.trim()],
      );
    });
  }

  // Puts the built-in relationships back to their starting frequencies. With
  // [deleteCustom], also deletes every other relationship.
  Future<void> resetRelationshipTypes({required bool deleteCustom}) =>
      transaction(() async {
        for (final entry in defaultRelationshipDays.entries) {
          await updateRelationshipFrequency(entry.key, entry.value);
        }
        if (deleteCustom) {
          // Built-in relationships are skipped by deleteRelationshipType.
          for (final name in (await loadRelationshipTypes()).keys) {
            await deleteRelationshipType(name);
          }
        }
      });

  @override // this is for how the database knows when to be created or when to persist between schema upgrades / new versions of the app
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createRelationshipTypes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.alterTable(
          // v2: reminder frequencies are now stored in minutes
          TableMigration(
            contacts,
            newColumns: [contacts.reminderIntervalMinutes],
            columnTransformer: {
              contacts.reminderIntervalMinutes: const CustomExpression<int>(
                'reminder_frequency_days * 1440', 
              )
            }
          )
        );
      }
      if (from < 3) {
        // v3: some dev databases were stamped v2 without ever getting the minutes column
        final rows = await customSelect('PRAGMA table_info(contacts)').get();
        final columns = rows.map((r) => r.read<String>('name')).toSet();
        if (!columns.contains('reminder_interval_minutes')) {
          if (columns.contains('reminder_frequency_days')) {
            await m.alterTable(
              TableMigration(
                contacts,
                newColumns: [contacts.reminderIntervalMinutes],
                columnTransformer: {
                  contacts.reminderIntervalMinutes: const CustomExpression<int>(
                    'reminder_frequency_days * 1440',
                  ),
                },
              ),
            );
          } else {
            await m.addColumn(contacts, contacts.reminderIntervalMinutes);
          }
        }
      }
      if (from < 4) {
        // v4: interaction history. Some dev databases already have the table
        if (!await _schemaHas('interactions')) {
          await m.createTable(interactions);
        }
        if (!await _schemaHas('idx_interactions_contact_date')) {
          await m.createIndex(idxInteractionsContactDate);
        }
      }
      if (from < 5) {
        // v5: saved relationship types and their default reminder frequencies
        await _createRelationshipTypes();
      }

      if (from < 6) {
        // v6: per-contact reminder frequency override flag.
        final cols = (await customSelect('PRAGMA table_info(contacts)').get())
            .map((r) => r.read<String>('name'))
            .toSet();
        if (!cols.contains('has_custom_reminder')) {
          await m.addColumn(contacts, contacts.hasCustomReminder);
        }
        // Clean up if the flag was accidentally written to interactions.
        final iCols = (await customSelect('PRAGMA table_info(interactions)').get())
            .map((r) => r.read<String>('name'))
            .toSet();
        if (iCols.contains('has_custom_reminder')) {
          await customStatement('ALTER TABLE interactions DROP COLUMN has_custom_reminder');
        }
        if (iCols.contains('reminder_interval_override')) {
          await customStatement('ALTER TABLE interactions DROP COLUMN reminder_interval_override');
        }
      }




    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  );

  // Whether a table or index called [name] exists in the database
  Future<bool> _schemaHas(String name) async {
    final rows = await customSelect(
      'SELECT 1 FROM sqlite_master WHERE name = ?',
      variables: [Variable.withString(name)],
    ).get();
    return rows.isNotEmpty;
  }
}
