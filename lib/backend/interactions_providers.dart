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

// Latest interaction date for every contact (contact id -> date)
final lastInteractionDatesProvider =
StreamProvider.autoDispose<Map<int, DateTime>>(
  (ref) => ref.watch(interactionsRepositoryProvider).watchLastInteractionDates(),
);

// How many interactions each contact had in the last 90 days (contact id -> count)
final recentInteractionCountsProvider =
  StreamProvider.autoDispose<Map<int, int>>(
    (ref) => ref.watch(interactionsRepositoryProvider).watchRecentCounts(),
  );