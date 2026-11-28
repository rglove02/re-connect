import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/interactions.dart';

part 'interactions_dao.g.dart';

// Data Access Object (DAO) for the Interactions table
@DriftAccessor(tables: [Interactions])
class InteractionsDao extends DatabaseAccessor<AppDatabase>
    with _$InteractionsDaoMixin {
  InteractionsDao(super.db);

  // Interactions for a contact, newest first
  Stream<List<InteractionEntity>> watchForContact(int contactId) =>
      (select(interactions)
            ..where((i) => i.contactId.equals(contactId))
            ..orderBy([(i) => OrderingTerm.desc(i.occurredAt)]))
          .watch();

  // The newest interaction for a contact, if any
  Future<InteractionEntity?> latestForContact(int contactId) =>
      (select(interactions)
            ..where((i) => i.contactId.equals(contactId))
            ..orderBy([(i) => OrderingTerm.desc(i.occurredAt)])
            ..limit(1))
          .getSingleOrNull();

  // The newest interaction for every contact that has at least one
  Stream<Map<int, DateTime>> watchLatestPerContact() {
    final latest = interactions.occurredAt.max();
    final query = selectOnly(interactions)
      ..addColumns([interactions.contactId, latest])
      ..groupBy([interactions.contactId]);

    return query.watch().map((rows) => {
      for (final row in rows)
        row.read(interactions.contactId)!: row.read(latest)!,
    });
  }

  // How many interactions each contact has had since [since]
  Stream<Map<int, int>> watchCountsSince(DateTime since) {
    final count = interactions.id.count();
    final query = selectOnly(interactions)
      ..addColumns([interactions.contactId, count])
      ..where(interactions.occurredAt.isBiggerOrEqualValue(since))
      ..groupBy([interactions.contactId]);

    return query.watch().map((rows) => {
      for (final row in rows)
        row.read(interactions.contactId)!: row.read(count)!,
    });
  }

  Future<int> insertInteraction(InteractionsCompanion entry) =>
      into(interactions).insert(entry);

  // Applies [changes] to the interaction with [id]. Returns rows updated.
  Future<int> updateById(int id, InteractionsCompanion changes) =>
      (update(interactions)..where((i) => i.id.equals(id))).write(changes);

  Future<int> deleteInteraction(int id) =>
      (delete(interactions)..where((i) => i.id.equals(id))).go();
}
