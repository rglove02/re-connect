/// A stretch of time reminders may be scheduled in, as minutes from midnight at
/// the start of a reminder day. Values of 24 * 60 or more fall after midnight.
class TimeWindow {
  const TimeWindow(this.startMinute, this.endMinute)
    : assert(endMinute > startMinute);

  final int startMinute;
  final int endMinute;

  int get length => endMinute - startMinute;
}

/// The times of day a user can choose to be reminded in.
///
/// Declared in the order they happen within a reminder day. Each window ends an
/// hour before the shown end time, because Android can deliver that late.
enum TimeSlot {
  morning('Morning', '6 AM – 12 PM', TimeWindow(6 * 60, 11 * 60)),
  afternoon('Afternoon', '12 PM – 5 PM', TimeWindow(12 * 60, 16 * 60)),
  evening('Evening', '5 PM – 9 PM', TimeWindow(17 * 60, 20 * 60)),
  night('Night', '9 PM – 6 AM', TimeWindow(21 * 60, 29 * 60));

  const TimeSlot(this.label, this.hours, this.window);

  final String label;
  final String hours;
  final TimeWindow window;

  /// Used when the user has not selected any slot.
  static const defaults = {morning, afternoon, evening};

  /// The windows for [selected] in day order, falling back to [defaults].
  static List<TimeWindow> windowsFor(Set<TimeSlot> selected) {
    final chosen = selected.isEmpty ? defaults : selected;
    return [
      for (final slot in values)
        if (chosen.contains(slot)) slot.window,
    ];
  }
}

/// A reminder day runs 6 AM to 6 AM, so a night shift shares one daily limit.
const reminderDayStartHour = 6;

/// The date (at midnight) of the reminder day that [time] belongs to.
DateTime reminderDayOf(DateTime time) => DateTime(
  time.year,
  time.month,
  time.hour < reminderDayStartHour ? time.day - 1 : time.day,
);
