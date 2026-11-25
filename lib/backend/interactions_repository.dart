import 'dart:async';

import '../models/interaction.dart';

/// This holds mock data for nowinteraction storage
abstract class InteractionsRepository {
  /// Emits interactions for [contactId], newest first.
  Stream<List<Interaction>> watchForContact(int contactId);

  Future<void> log({
    required int contactId,
    required InteractionType type,
    String? note,
  });

  Future<DateTime?> lastInteractionAt(int contactId);
}

/// In-memory implementation of 'InteractionsRepository' for testing and development purposes.
class InMemoryInteractionsRepository implements InteractionsRepository {
  InMemoryInteractionsRepository() : _items = [..._seed()] {
    _nextId = _items.fold<int>(0, (m, i) => i.id > m ? i.id : m) + 1;
  }

  final List<Interaction> _items;
  late int _nextId;
  final _controller = StreamController<void>.broadcast();

  @override
  // Emits interactions for contactId, newest first.
  Stream<List<Interaction>> watchForContact(int contactId) async* {
    yield _forContact(contactId);
    await for (final _ in _controller.stream) {
      yield _forContact(contactId);
    }
  }

  @override
  // Logs a new interaction for a specific contact.
  Future<void> log({
    required int contactId,
    required InteractionType type,
    String? note,
  }) async {
    final trimmed = note?.trim();
    _items.add(
      Interaction(
        id: _nextId++,
        contactId: contactId,
        type: type,
        occurredAt: DateTime.now(),
        note: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      ),
    );
    _controller.add(null);
  }

  @override
  Future<DateTime?> lastInteractionAt(int contactId) async {
    final list = _forContact(contactId);
    return list.isEmpty ? null : list.first.occurredAt;
  }

  List<Interaction> _forContact(int contactId) {
    final list = _items.where((i) => i.contactId == contactId).toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return List.unmodifiable(list);
  }

  // Mock data until the DB is wired up. Contact ids here are placeholders.
  static List<Interaction> _seed() {
    final now = DateTime.now();
    return [
      Interaction(
        id: 1,
        contactId: 1,
        type: InteractionType.phoneCall,
        occurredAt: now.subtract(const Duration(days: 2)),
        note: 'Caught up about the new job.',
      ),
      Interaction(
        id: 2,
        contactId: 1,
        type: InteractionType.text,
        occurredAt: now.subtract(const Duration(days: 9)),
      ),
      Interaction(
        id: 3,
        contactId: 1,
        type: InteractionType.inPerson,
        occurredAt: now.subtract(const Duration(days: 20)),
        note: 'Coffee downtown.',
      ),
      Interaction(
        id: 4,
        contactId: 1,
        type: InteractionType.socialMedia,
        occurredAt: now.subtract(const Duration(days: 33)),
      ),
      Interaction(
        id: 5,
        contactId: 1,
        type: InteractionType.text,
        occurredAt: now.subtract(const Duration(days: 41)),
        note: 'Birthday wishes.',
      ),
      Interaction(
        id: 6,
        contactId: 1,
        type: InteractionType.phoneCall,
        occurredAt: now.subtract(const Duration(days: 60)),
      ),
    ];
  }
}
