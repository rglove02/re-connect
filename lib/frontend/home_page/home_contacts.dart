import '../../backend/contacts_repository.dart';
import '../../models/contact.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../backend/contacts_providers.dart';
import '../../backend/interactions_providers.dart';
import '../../backend/reminders/due_date.dart';

// Converts database contact into simpler Contact the home map draws from.
Contact contactFromEntity(
  ContactEntity entity, {
    required Map<int, DateTime> lastDates,
    required Map<int, int> recentCounts,
    required DateTime now,
  }) {
    final label = entity.relationshipLabel.trim();
    final last = lastDates[entity.id];

    return Contact(
      id: entity.id.toString(),
      name: entity.name,
      tag: label.isEmpty ? null : label,
      recentCount: recentCounts[entity.id] ?? 0,
      lastContactedAt: last,
      photoPath: entity.photoUri,
      isOverdue: entity.notificationsEnabled &&
        isOverdue(
          lastContactedAt: last,
          createdAt: entity.createdAt,
          intervalMinutes: entity.reminderIntervalMinutes,
          now: now,
        ),
  );
}

// Ticks every minutes so overdue dots appear while the app is open
final minuteTickProvider = StreamProvider.autoDispose<DateTime>(
  (ref) => Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now()),
);

// Contacts plus how often you talk to each one and whether they're overdue
final homeContactsProvider =
  Provider.autoDispose<AsyncValue<List<Contact>>>((ref) {
    ref.watch(minuteTickProvider);

    final contacts = ref.watch(contactsProvider);
    final lastDates = ref.watch(lastInteractionDatesProvider);
    final counts = ref.watch(recentInteractionCountsProvider);

    for (final source in [contacts, lastDates, counts]) {
      if (source.hasError) {
        return AsyncError(source.error!, source.stackTrace ?? StackTrace.current);
      }
    }

    final entities = contacts.asData?.value;
    final last = lastDates.asData?.value;
    final recent = counts.asData?.value;
    if (entities == null || last == null || recent == null) {
      return const AsyncLoading();
    }

    final now = DateTime.now();
    return AsyncData([
      for (final entity in entities)
        contactFromEntity(entity, lastDates: last, recentCounts: recent, now: now),
    ]);
  });