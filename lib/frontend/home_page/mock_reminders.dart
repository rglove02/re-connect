import '../../models/reminder.dart';

// A date from today at midnight
DateTime _inDays(int days) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + days);
}

// Fake reminders for demo
final List<Reminder> mockReminders = [
  Reminder(id: 'r1', contactId: '3', contactName: 'Robyn Q', type: ReminderType.reachOut, date: _inDays(0)),
  Reminder(id: 'r2', contactId: '4', contactName: 'Riley Star', type: ReminderType.birthday, date: _inDays(2)),
  Reminder(id: 'r3', contactId: '1', contactName: 'Mom', type: ReminderType.reachOut, date: _inDays(3)),
  Reminder(id: 'r4', contactId: '16', contactName: 'Elle Thompson', type: ReminderType.birthday, date: _inDays(5)),
  Reminder(id: 'r5', contactId: '7', contactName: 'Ethan Yuval', type: ReminderType.reachOut, date: _inDays(6)),
  Reminder(id: 'r6', contactId: '14', contactName: 'Grandma', type: ReminderType.reachOut, date: _inDays(9)),
  Reminder(id: 'ry', contactId: '9', contactName: 'Laira Smith', type: ReminderType.birthday, date: _inDays(12)),
];