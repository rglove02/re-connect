import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/backend/reminders/due_date.dart';

void main() {
  const twoWeeks = 14 * 24 * 60;

  group('short (test) intervals', () {
    final created = DateTime(2026, 11, 20, 10, 0);

    test('due exactly one interval after being added', () {
      expect(
        dueAt(lastContactedAt: null, createdAt: created, intervalMinutes: 5),
        DateTime(2026, 11, 20, 10, 5),
      );
    });

    test('not overdue just before, overdue at the due time', () {
      bool overdueAt(DateTime now) => isOverdue(
        lastContactedAt: null,
        createdAt: created,
        intervalMinutes: 5,
        now: now,
      );
    
    expect(overdueAt(DateTime(2026, 11, 20, 10, 4)), isFalse);
    expect(overdueAt(DateTime(2026, 11, 20, 10, 5)), isTrue);
    });

    test('a newer interaction resets the timer', () {
      expect(
        dueAt(
          lastContactedAt: DateTime(2026, 11, 20, 11, 0),
          createdAt: created,
          intervalMinutes: 5,
        ),
        DateTime(2026, 11, 20, 11, 5),
      );
    });
  });

  group('day intervals', () {
    final created = DateTime(2026, 11, 1, 12, 0);

    test('due at 6AM, N reminder days after the last interaction', () {
      expect(
        dueAt(
          lastContactedAt: DateTime(2026, 11, 10, 15, 0),
          createdAt: created,
          intervalMinutes: twoWeeks,
        ),
        DateTime(2026, 11, 24, 6),
      );
    });

    test('an interaction before 6 AM counts as the previous day', () {
      expect(
        dueAt(
          lastContactedAt: DateTime(2026, 11, 10, 2, 0),
          createdAt: created,
          intervalMinutes: twoWeeks,
        ),
        DateTime(2026, 11, 23, 6),
      );
    });

    test('rolls over into the next month', () {
      expect(
        dueAt(
          lastContactedAt: DateTime(2026, 11, 24, 9, 0),
          createdAt: created,
          intervalMinutes: twoWeeks,
        ),
        DateTime(2026, 12, 8, 6),
      );
    });
  });
}