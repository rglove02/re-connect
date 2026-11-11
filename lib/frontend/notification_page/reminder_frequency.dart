/// How often someone should be reminded.
///
/// This is an enum of ReminderFrequnicies available. Subject to change
enum ReminderFrequency {
  everyTwoDays('Every 2 days', 2),
  everyThreeDays('Every 3 days', 3),
  everyFiveDays('Every 5 days', 5),
  weekly('Weekly', 7),
  biWeekly('Bi-weekly (every 2 weeks)', 14),
  monthly('Monthly', 30),
  everyTwoMonths('Every 2 months', 60);

  const ReminderFrequency(this.label, this.days);

  /// Text shown to the user.
  final String label;

  /// Length in days
  final int days;
}

/// Mock relationship groups and their starting frequency (placeholder values).
const Map<String, ReminderFrequency> mockGroupFrequencies = {
  'Family': ReminderFrequency.weekly,
  'Friends': ReminderFrequency.biWeekly,
  'Acquaintance': ReminderFrequency.monthly,
  'Colleague': ReminderFrequency.biWeekly,
  'Professional': ReminderFrequency.monthly,
};
