enum ReminderType { reachOut, birthday }

class Reminder {
  final String id;
  final String contactId;
  final String contactName;
  final ReminderType type;
  final DateTime date;

  const Reminder({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.type,
    required this.date,
  });
}