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
  int get schemaVersion => 4;

  @override // this is for how the database knows when to be created or when to persist between schema upgrades / new versions of the app
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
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
