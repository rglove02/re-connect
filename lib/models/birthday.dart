import 'package:intl/intl.dart';

// Helpers for birthdays with or without a birth year.
class Birthday {
  const Birthday._();

  // Use a leap year when the birth year is unknown.
  static const int _referenceYear = 2000;

  // Extract the month, day and optional year.
  static int month(String value) {
    final parts = value.split('-');
    return int.parse(parts[parts.length - 2]);
  }

  static int day(String value) {
    return int.parse(value.split('-').last);
  }

  static int? year(String value) {
    final parts = value.split('-');

    return parts.length == 3
        ? int.parse(parts.first)
        : null;
  }

  // Returns the number of valid days in a month.
  static int daysInMonth(int month, {int? year}) {
    return DateTime.utc(
      year ?? _referenceYear,
      month + 1,
      0,
    ).day;
  }

  // Checks whether a selected date is valid.
  static bool isValidMonthDay(int month, int day, {int? year}) {
    final now = DateTime.now();

    if (month < 1 || month > 12) {
      return false;
    }

    if (year != null && (year < 1 || year > now.year)) {
      return false;
    }

    if (day < 1 || day > daysInMonth(month, year: year)) {
      return false;
    }

    // A birthday with a birth year cannot be in the future.
    if (year != null &&
        DateTime(year, month, day).isAfter(now)) {
      return false;
    }

    return true;
  }

  // Accepts MM-DD or YYYY-MM-DD.
  static bool isValid(String value) {
    if (!RegExp(r'^(?:\d{4}-)?\d{2}-\d{2}$').hasMatch(value)) {
      return false;
    }

    return isValidMonthDay(
      month(value),
      day(value),
      year: year(value),
    );
  }

  // Converts a selected date into the database format.
  static String fromMonthDay(int month, int day, {int? year}) {
    final monthDay =
        '${month.toString().padLeft(2, '0')}-'
        '${day.toString().padLeft(2, '0')}';

    final value = year == null
        ? monthDay
        : '${year.toString().padLeft(4, '0')}-$monthDay';

    if (!isValid(value)) {
      throw ArgumentError('Invalid birthday');
    }

    return value;
  }

  // Displays the birth year only if provided.
  static String format(String value) {
    if (!isValid(value)) {
      return 'Invalid birthday';
    }

    final birthYear = year(value);

    return DateFormat(
      birthYear == null ? 'MMMM d' : 'MMMM d, y',
    ).format(
      DateTime.utc(
        birthYear ?? _referenceYear,
        month(value),
        day(value),
      ),
    );
  }

  // Returns the month name for the birthday picker.
  static String monthName(int month) {
    return DateFormat('MMMM').format(
      DateTime.utc(_referenceYear, month, 1),
    );
  }
}
