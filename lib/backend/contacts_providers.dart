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

// Provider for generating unique relationship tags from saved contacts
final relationshipTagsProvider = Provider.autoDispose<List<String>>((ref) {
  final contacts = ref.watch(contactsProvider).asData?.value ?? [];

  final tags = <String, String>{};

  for (final contact in contacts) {
    final label = contact.relationshipLabel.trim();

    if (label.isNotEmpty) {
      tags.putIfAbsent(
        label.toLowerCase(),
        () => label[0].toUpperCase() + label.substring(1).toLowerCase(),
      );
    }
  }

  return tags.values.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
});