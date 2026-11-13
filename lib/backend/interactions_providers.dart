import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/interaction.dart';
import 'interactions_repository.dart';

/// Placeholder type until repo is created
final interactionsRepositoryProvider = Provider<InteractionsRepository>(
  (ref) => InMemoryInteractionsRepository(),
);

// StreamProvider for watching interactions for a specific contact
final contactInteractionsProvider =
    StreamProvider.autoDispose.family<List<Interaction>, int>(
  (ref, contactId) =>
      ref.watch(interactionsRepositoryProvider).watchForContact(contactId),
);
