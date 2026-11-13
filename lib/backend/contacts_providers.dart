import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'contacts_repository.dart';
import 'phone_contacts_service.dart';

// Providers for the contacts feature
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// Provider for the PhoneContactsService
final phoneContactsServiceProvider = Provider<PhoneContactsService>((ref) => const PhoneContactsService()
);

// Provider for the ContactsRepository
final contactsRepositoryProvider = Provider<ContactsRepository>((ref) => 
  ContactsRepository(ref.watch(appDatabaseProvider),
  ref.watch(phoneContactsServiceProvider)),
);

// StreamProvider for watching contacts
final contactsProvider = StreamProvider.autoDispose<List<ContactEntity>>((ref) => ref.watch(contactsRepositoryProvider).watchContacts(),
);