import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/interaction.dart';
import 'contacts_providers.dart';
import 'interactions_repository.dart';

// Provider for the database-backed InteractionsRepository
final interactionsRepositoryProvider = Provider<InteractionsRepository>(
  (ref) => InteractionsRepository(ref.watch(appDatabaseProvider)),
);

// StreamProvider for watching interactions for a specific contact
final contactInteractionsProvider =
    StreamProvider.autoDispose.family<List<Interaction>, int>(
  (ref, contactId) =>
      ref.watch(interactionsRepositoryProvider).watchForContact(contactId),
);
