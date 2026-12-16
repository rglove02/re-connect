import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../backend/contacts_providers.dart';
import '../../backend/contacts_repository.dart';
import '../../backend/interactions_providers.dart';
import '../../backend/reminders/due_date.dart';
import '../../models/reminder.dart';
import '../../models/birthday.dart';
import 'home_contacts.dart';

const maxUpcomingReminders = 7;

// Builds "Reach out" reminders: soonest due first (overdue contacts come first), capped at [limit].
// Contacts with notifications turned off are skipped.
List<Reminder> buildReachOutReminders(
  List<ContactEntity> contacts, {
  required Map<int, DateTime> lastDates,
  int limit = maxUpcomingReminders,
}) {
  final reminders = <Reminder>[
    for (final contact in contacts)
      if (contact.notificationsEnabled)
        Reminder(
          id: 'reach-out-${contact.id}',
          contactId: contact.id.toString(),
          contactName: contact.name,
          type: ReminderType.reachOut,
          date: dueAt(
            lastContactedAt: lastDates[contact.id],
            createdAt: contact.createdAt,
            intervalMinutes: contact.reminderIntervalMinutes,
          ),
        ),
  ];
  reminders.sort((a, b) => a.date.compareTo(b.date));
  return reminders.take(limit).toList();
}

// Combines reach-out and birthday reminders
List<Reminder> buildUpcomingReminders(
  List<ContactEntity> contacts, {
  required Map<int, DateTime> lastDates,
  required DateTime now,
  int limit = maxUpcomingReminders,
}) {
  final reminders = buildReachOutReminders(
    contacts,
    lastDates: lastDates,
    limit: limit,
  );

  // Add birthday reminders
  for (final contact in contacts) {
    final birthday = contact.birthday;

    if (birthday == null) continue;

    final date = Birthday.nextOccurrence(birthday, now: now);

    if (date == null) continue;

    reminders.add(
      Reminder(
        id: 'birthday-${contact.id}',
        contactId: contact.id.toString(),
        contactName: contact.name,
        type: ReminderType.birthday,
        date: date,
        birthdayAge: Birthday.ageOn(birthday, date),
      ),
    );
  }

  reminders.sort((a, b) => a.date.compareTo(b.date));

  return reminders.take(limit).toList();
}

final homeRemindersProvider =
    Provider.autoDispose<AsyncValue<List<Reminder>>>((ref) {
  ref.watch(minuteTickProvider);

  final contacts = ref.watch(contactsProvider);
  final lastDates = ref.watch(lastInteractionDatesProvider);

  for (final source in [contacts, lastDates]) {
    if (source.hasError) {
      return AsyncError(source.error!, source.stackTrace ?? StackTrace.current);
    }
  }

  final entities = contacts.asData?.value;
  final last = lastDates.asData?.value;
  if (entities == null || last == null) return const AsyncLoading();

  return AsyncData(
    buildUpcomingReminders(
      entities,
      lastDates: last,
      now: DateTime.now(),
    ),
  );
});
