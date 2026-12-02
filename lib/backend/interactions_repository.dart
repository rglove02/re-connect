import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../models/interaction.dart';

/// Stores and reads interactions from the database.
class InteractionsRepository {
  InteractionsRepository(this._db);

  final AppDatabase _db;

  /// Emits interactions for [contactId], newest first.
  Stream<List<Interaction>> watchForContact(int contactId) => _db
      .interactionsDao
      .watchForContact(contactId)
      .map((rows) => rows.map(_toModel).toList(growable: false));

  /// Logs a new interaction. [occurredAt] defaults to now.
  Future<void> log({
    required int contactId,
    required InteractionType type,
    String? note,
    DateTime? occurredAt,
    InteractionSource source = InteractionSource.manual
  }) async {
    final trimmed = note?.trim();
    await _db.interactionsDao.insertInteraction(
      InteractionsCompanion.insert(
        contactId: contactId,
        type: type,
        occurredAt: Value(occurredAt ?? DateTime.now()),
        note: Value((trimmed == null || trimmed.isEmpty) ? null : trimmed),
        source: Value(source)
      ),
    );
  }

  /// When [contactId] was last interacted with, or null if never.
  Future<DateTime?> lastInteractionAt(int contactId) async =>
      (await _db.interactionsDao.latestForContact(contactId))?.occurredAt;

  /// The latest interaction date for every contact (contact id -> date)
  Stream<Map<int, DateTime>> watchLastInteractionDates() =>
    _db.interactionsDao.watchLatestPerContact();

  /// How many interactions each contact had in the last [days] days
  Stream<Map<int, int>> watchRecentCounts({int days = 90}) =>
    _db.interactionsDao.watchCountsSince(
      DateTime.now().subtract(Duration(days: days)),
    );
   
  /// Edits an existing interaction. A blank [note] clears the note.
  Future<void> update({
    required int id,
    required InteractionType type,
    required DateTime occurredAt,
    String? note,
  }) async {
    final trimmed = note?.trim();
    await _db.interactionsDao.updateById(
      id,
      InteractionsCompanion(
        type: Value(type),
        occurredAt: Value(occurredAt),
        note: Value((trimmed == null || trimmed.isEmpty) ? null : trimmed),
      ),
    );
  }

  Future<bool> logDetectedCall({
    required int contactId,
    required DateTime occurredAt
  }) {
    final at = DateTime.fromMillisecondsSinceEpoch(
      (occurredAt.millisecondsSinceEpoch ~/ 1000) * 1000
    );
    final dayStart = DateTime(at.year, at.month, at.day);
    final dayEnd = DateTime(at.year, at.month, at.day + 1);

    return _db.transaction(() async {
      final dao = _db.interactionsDao;
      if (await dao.existsDetectedCallAt(contactId, at) || await dao.existsUserLoggedCallBetween(contactId, dayStart, dayEnd)) {
        return false;
      }
      await dao.insertInteraction(
        InteractionsCompanion.insert(contactId: contactId, type: InteractionType.phoneCall, occurredAt: Value(at), source: const Value(InteractionSource.callLog))
      );
      return true;
    });
  }

  Interaction _toModel(InteractionEntity e) => Interaction(
    id: e.id,
    contactId: e.contactId,
    type: e.type,
    occurredAt: e.occurredAt,
    note: e.note,
    source: e.source,
  );
}
