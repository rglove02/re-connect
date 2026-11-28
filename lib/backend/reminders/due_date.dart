import '../../models/reminder_interval.dart';
import '../../models/time_slot.dart';

DateTime dueAt({
  required DateTime? lastContactedAt,
  required DateTime createdAt,
  required int intervalMinutes,
}) {
  final anchor = lastContactedAt ?? createdAt;

  // Test intervals (under a day) are exact
  if (ReminderInterval.isShort(intervalMinutes)) {
    return anchor.add(Duration(minutes: intervalMinutes));
  }

  // Day intervals count remidner days (6 AM to 6 AM) like the planner
  final day = reminderDayOf(anchor);
  return DateTime(
    day.year,
    day.month,
    day.day + ReminderInterval.days(intervalMinutes),
    reminderDayStartHour,
  );
}

// Whether the contact is due at [now]
bool isOverdue({
  required DateTime? lastContactedAt,
  required DateTime createdAt,
  required int intervalMinutes,
  required DateTime now,
}) =>
    !now.isBefore(dueAt(
      lastContactedAt: lastContactedAt,
      createdAt: createdAt,
      intervalMinutes: intervalMinutes,
    ));
