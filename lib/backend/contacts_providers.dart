import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/app_database.dart';
import 'contacts_repository.dart';
import 'phone_contacts_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final phoneContactsServiceProvider = Provider<PhoneContactsService>((ref) => const PhoneContactsService()
);

final contactsRepositoryProvider = Provider<ContactsRepository>((ref) => 
  ContactsRepository(ref.watch(appDatabaseProvider),
  ref.watch(phoneContactsServiceProvider)),
);

final contactsProvider = StreamProvider.autoDispose<List<ContactEntity>>((ref) => ref.watch(contactsRepositoryProvider).watchContacts(),
);