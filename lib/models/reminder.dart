enum ReminderType { reachOut, birthday }

// A class representing a reminder for a specific contact, including details such as the reminder's ID, 
// associated contact information, type of reminder, and the date of the reminder.
class Reminder {
  final String id;
  final String contactId;
  final String contactName;
  final ReminderType type;
  final DateTime date;
  final int? birthdayAge;

  const Reminder({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.type,
    required this.date,
    this.birthdayAge,
  });
}