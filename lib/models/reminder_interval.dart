

class ReminderInterval {
  const ReminderInterval._();

  static const minutesPerDay = 24 * 60;

  static const defaultMinutes = 14 * minutesPerDay;

  static const presets = <int>[
    2, 3, 4, 5,
    2 * minutesPerDay,
    3 * minutesPerDay,
    5 * minutesPerDay,
    7 * minutesPerDay,
    14 * minutesPerDay,
    30 * minutesPerDay,
    60 * minutesPerDay,
  ];

  static bool isShort(int minutes) => minutes < minutesPerDay;

  static int days(int minutes) {
    final d = minutes ~/ minutesPerDay;
    return d < 1 ? 1 : d;
  }

  static String chipLabel(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    }
    if (minutes < minutesPerDay) {
      return '${minutes ~/ 60} hr';
    }
    final d = minutes ~/ minutesPerDay;
    return d == 1 ? '1 day' : '$d days';
  }

  static String describe(int minutes) {
    if (minutes < 60) {
      return 'Every $minutes ${minutes == 1 ? 'minute' : 'minutes'}';
    }
    if (minutes < minutesPerDay) {
      final h = minutes ~/ 60;
      return 'Every $h ${h == 1 ? 'hour' : 'hours'}';
    }
    final d = minutes ~/ minutesPerDay;
    if (d == 1) {
      return 'Every day';
    }
    if (d == 7) {
      return 'Every week';
    }
    if (d == 14) {
      return 'Every 2 weeks';
    }
    if (d == 30) {
      return 'Every 30 days';
    }
    return 'Every $d days';
  }
}