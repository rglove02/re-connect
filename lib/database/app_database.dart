import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'contact_platform.dart';
import 'daos/contacts_dao.dart';
import 'tables/contacts.dart';

part 'app_database.g.dart';

// Main database class for the application
@DriftDatabase(tables: [Contacts], daos: [ContactsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 're_connect'));

  @override
  int get schemaVersion => 2;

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
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    }
  );
}