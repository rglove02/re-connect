import 'package:flutter_test/flutter_test.dart';
import 'package:re_connect/backend/contacts_repository.dart';
import 'package:re_connect/backend/reminders/reminder_planner.dart';
import 'package:re_connect/database/contact_platform.dart';
import 'package:re_connect/models/reminder_interval.dart';
import 'package:re_connect/models/time_slot.dart';

const planner = ReminderPlanner();
final longAgo = DateTime(2026, 1, 1);
final dawn = DateTime(2026, 11, 25, 6);

ContactEntity contact(int id, {int days = 14, DateTime? createdAt}) =>
    ContactEntity(
      id: id,
      name: 'Contact $id',
      relationshipLabel: '',
      reminderIntervalMinutes: days * ReminderInterval.minutesPerDay,
      notes: '',
      countsAsContactPlatforms: const PlatformSetConverter()
          .fromSql(kAllPlatformsDefault),
      notificationsEnabled: true,
      createdAt: createdAt ?? longAgo,
    );

List<ContactEntity> contacts(int count) =>
    [for (var i = 1; i <= count; i++) contact(i)];

List<PlannedReminder> run(
  List<ContactEntity> list, {
  DateTime? now,
  Set<TimeSlot> slots = const {TimeSlot.morning, TimeSlot.evening},
  int limit = 5,
  int perTime = 2,
  int budget = 200,
  Iterable<ReminderRecord> reminded = const [],
}) => planner.plan(
  contacts: list,
  now: now ?? dawn,
  lastContactedAt: const {},
  budget: budget,
  windows: TimeSlot.windowsFor(slots),
  dailyLimit: limit,
  perTime: perTime,
  alreadyReminded: reminded,
);

List<PlannedReminder> onDay(List<PlannedReminder> plan, DateTime day) =>
    plan.where((r) => reminderDayOf(r.fireAt) == day).toList();

/// "id@H:mm" for each reminder on [day].
List<String> times(List<PlannedReminder> plan, [DateTime? day]) => [
  for (final r in onDay(plan, day ?? DateTime(2026, 11, 25)))
    '${r.contactId}@${r.fireAt.hour}:${r.fireAt.minute.toString().padLeft(2, '0')}',
];

List<ReminderRecord> records(Iterable<PlannedReminder> plan) =>
    [for (final r in plan) (contactId: r.contactId, fireAt: r.fireAt)];

void main() {
  test('4 due are sent as two pairs', () {
    expect(times(run(contacts(4))), ['1@7:20', '2@7:20', '3@18:40', '4@18:40']);
  });

  test('5 due use all three positions', () {
    expect(times(run(contacts(5))), [
      '1@7:20', '2@7:20', '5@10:00', '3@18:40', '4@18:40',
    ]);
  });

  test('7 due with a limit of 5 moves 2 to the front of the next day', () {
    final plan = run(contacts(7));

    expect(times(plan), hasLength(5));
    expect(
      times(plan, DateTime(2026, 11, 26)),
      ['6@7:20', '7@7:20'],
    );
  });

  test('a limit of 7 keeps all 7 on the same day', () {
    expect(times(run(contacts(7), limit: 7)), hasLength(7));
  });

  test('1 per time gives every reminder its own time', () {
    expect(times(run(contacts(5), perTime: 1)), [
      '1@6:48', '4@8:24', '2@10:00', '5@17:36', '3@19:12',
    ]);
  });

  test('5 per time sends a full day together', () {
    expect(times(run(contacts(5), perTime: 5)), [
      for (var id = 1; id <= 5; id++) '$id@10:00',
    ]);
  });

  test('never exceeds the daily limit or the number per time', () {
    for (var limit = 1; limit <= 10; limit++) {
      for (var size = 1; size <= 5; size++) {
        for (final slot in TimeSlot.values) {
          final plan = run(
            contacts(25),
            slots: {slot},
            limit: limit,
            perTime: size,
          );
          final perDay = <DateTime, int>{};
          final together = <DateTime, int>{};
          for (final r in plan) {
            perDay.update(reminderDayOf(r.fireAt), (n) => n + 1, ifAbsent: () => 1);
            together.update(r.fireAt, (n) => n + 1, ifAbsent: () => 1);
          }
          expect(perDay.values.every((n) => n <= limit), isTrue);
          expect(together.values.every((n) => n <= size), isTrue);
        }
      }
    }
  });

  test('every reminder falls inside a selected slot', () {
    for (final r in run(contacts(25), limit: 10)) {
      final minute = r.fireAt.hour * 60 + r.fireAt.minute;
      expect(
        (minute >= 6 * 60 && minute < 11 * 60) ||
            (minute >= 17 * 60 && minute < 20 * 60),
        isTrue,
        reason: '${r.fireAt}',
      );
    }
  });

  test('no selected slot uses morning, afternoon and evening', () {
    expect(
      times(run(contacts(5), slots: {})),
      times(run(contacts(5), slots: TimeSlot.defaults)),
    );
  });

  test('night reminders after midnight count toward the previous day', () {
    final plan = run(contacts(10), slots: {TimeSlot.night});
    final first = onDay(plan, DateTime(2026, 11, 25));

    expect(first, hasLength(5));
    expect(first.last.fireAt, DateTime(2026, 11, 26, 3, 40));
  });

  test('a sync at 2 AM still plans the rest of the night', () {
    final plan = run(
      contacts(5),
      now: DateTime(2026, 11, 26, 2),
      slots: {TimeSlot.night},
    );

    // Only the 3:40 position is left in the 25th's reminder day.
    expect(times(plan), ['1@3:40', '2@3:40']);
  });

  test('resync does not repeat reminders that already fired', () {
    final list = contacts(5);
    final morning = run(list);
    final later = DateTime(2026, 11, 25, 8);
    final fired = records(morning.where((r) => !r.fireAt.isAfter(later)));

    final resynced = run(list, now: later, reminded: fired);

    expect(times(resynced), ['5@10:00', '3@18:40', '4@18:40']);
  });

  test('repeated resyncs keep the daily limit', () {
    final list = contacts(9);
    final morning = run(list);
    final evening = DateTime(2026, 11, 25, 19);
    final fired = records(onDay(morning, DateTime(2026, 11, 25)));

    expect(times(run(list, now: evening, reminded: fired)), isEmpty);
  });

  test('opening the app daily still gives everyone a turn', () {
    final list = contacts(7);
    var sent = <ReminderRecord>[];
    final remindedIds = <int>[];

    for (var day = 25; day <= 28; day++) {
      final morning = DateTime(2026, 11, day, 6);
      final today = onDay(
        run(list, now: morning, reminded: sent),
        DateTime(2026, 11, day),
      );
      remindedIds.addAll(today.map((r) => r.contactId));
      sent = [...sent, ...records(today)];
    }

    // Everyone once, and nobody again before their 14 days are up.
    expect(remindedIds..sort(), [1, 2, 3, 4, 5, 6, 7]);
  });

  test('a resync the next day keeps the plan made the day before', () {
    final list = contacts(7);
    final first = run(list);
    final sent = records(onDay(first, DateTime(2026, 11, 25)));

    final next = run(list, now: DateTime(2026, 11, 26, 6), reminded: sent);

    expect(
      times(next, DateTime(2026, 11, 26)),
      times(first, DateTime(2026, 11, 26)),
    );
  });

  test('logging contact after a reminder restarts the interval from then', () {
    final plan = planner.plan(
      contacts: [contact(1, days: 7)],
      now: DateTime(2026, 11, 27, 6),
      lastContactedAt: {1: DateTime(2026, 11, 26, 12)},
      budget: 10,
      alreadyReminded: [(contactId: 1, fireAt: DateTime(2026, 11, 25, 8))],
    );

    expect(reminderDayOf(plan.first.fireAt), DateTime(2026, 12, 3));
  });

  test('lowering the limit mid-day counts what already fired', () {
    final list = contacts(5);
    final later = DateTime(2026, 11, 25, 11);
    final fired = records(run(list).where((r) => !r.fireAt.isAfter(later)));

    expect(times(run(list, now: later, limit: 2, reminded: fired)), isEmpty);
  });

  test('when every position has passed, reminders move to tomorrow', () {
    final plan = run(contacts(3), now: DateTime(2026, 11, 25, 22));

    expect(times(plan), isEmpty);
    expect(times(plan, DateTime(2026, 11, 26)), hasLength(3));
  });

  test('a contact repeats after its interval, across a month boundary', () {
    final plan = run([contact(1, days: 7, createdAt: DateTime(2026, 11, 21, 12))]);

    expect(
      plan.take(2).map((r) => reminderDayOf(r.fireAt)),
      [DateTime(2026, 11, 28), DateTime(2026, 12, 5)],
    );
  });

  test('a 60 day contact is planned beyond the next month', () {
    final plan = run([contact(1, days: 60, createdAt: dawn)]);

    expect(reminderDayOf(plan.first.fireAt), DateTime(2027, 1, 24));
  });

  test('a minute-based contact is first reminded one interval later', () {
    final every2 = contact(1, createdAt: dawn)
        .copyWith(reminderIntervalMinutes: 2);
    final plan = run([every2]);

    expect(
      plan.take(2).map((r) => r.fireAt),
      [DateTime(2026, 11, 25, 6, 2), DateTime(2026, 11, 25, 6, 4)],
    );
  });

  test('a resync keeps the next minute-based reminder', () {
    final every2 = contact(1, createdAt: dawn)
        .copyWith(reminderIntervalMinutes: 2);
    final plan = run([every2], now: DateTime(2026, 11, 25, 6, 3));

    expect(plan.first.fireAt, DateTime(2026, 11, 25, 6, 4));
  });

  test('the plan is trimmed to the budget, soonest first', () {
    final plan = run(contacts(200), limit: 10, budget: 60);

    expect(plan, hasLength(60));
    expect(reminderDayOf(plan.last.fireAt), DateTime(2026, 11, 30));
  });
}
