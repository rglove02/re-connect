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
// Saved relationship types and their default reminder frequencies.
final relationshipTypesProvider = FutureProvider<Map<String, int>>((ref) =>
    ref.watch(appDatabaseProvider).loadRelationshipTypes());

// Default filters are always available; custom filters require a contact.
final relationshipTagsProvider = Provider.autoDispose<List<String>>((ref) {
  final contacts = ref.watch(contactsProvider).asData?.value ?? [];
  final types = ref.watch(relationshipTypesProvider).asData?.value ?? {};
  final tags = <String, String>{
    'family': 'Family',
    'friend': 'Friend',
    'acquaintance': 'Acquaintance',
    'colleague': 'Colleague',
  };
  for (final contact in contacts) {
    final label = contact.relationshipLabel.trim();
    if (label.isNotEmpty) {
      tags.putIfAbsent(label.toLowerCase(), () => types.keys.firstWhere(
        (name) => name.toLowerCase() == label.toLowerCase(), orElse: () => label));
    }
  }
  return tags.values.toList();
});
