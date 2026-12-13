import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

void main() {
  const Duration tokyo = Duration(hours: 9);

  test('next date follows the scheduled day, not a completion day', () {
    final CalendarDate scheduled = CalendarDate(year: 2026, month: 10, day: 15);
    final CalendarDate completedLate = CalendarDate(
      year: 2026,
      month: 10,
      day: 16,
    );
    final ActionInterval everyOtherDay = ActionInterval(days: 2);

    expect(
      nextScheduledDate(scheduledOn: scheduled, interval: everyOtherDay),
      CalendarDate(year: 2026, month: 10, day: 17),
    );
    expect(
      nextScheduledDate(scheduledOn: scheduled, interval: ActionInterval()),
      CalendarDate(year: 2026, month: 10, day: 16),
    );
    expect(
      nextScheduledDate(scheduledOn: completedLate, interval: everyOtherDay),
      isNot(CalendarDate(year: 2026, month: 10, day: 17)),
    );
    expect(
      plusCalendarDays(CalendarDate(year: 2024, month: 2, day: 28), 1),
      CalendarDate(year: 2024, month: 2, day: 29),
    );
  });

  test('later action defaults add earlier goals times intervals', () {
    final CalendarDate first = CalendarDate(year: 2026, month: 10, day: 1);
    const List<ActionStartSpan> earlier = <ActionStartSpan>[
      ActionStartSpan(goalConsecutiveCount: 7, intervalDays: 1),
      ActionStartSpan(goalConsecutiveCount: 10, intervalDays: 1),
    ];
    expect(
      defaultLaterActionStartOn(
        firstStartOn: first,
        preceding: earlier.sublist(0, 1),
      ),
      CalendarDate(year: 2026, month: 10, day: 8),
    );
    expect(
      defaultLaterActionStartOn(firstStartOn: first, preceding: earlier),
      CalendarDate(year: 2026, month: 10, day: 18),
    );
    expect(
      defaultLaterActionStartOn(
        firstStartOn: first,
        preceding: <ActionStartSpan>[
          ActionStartSpan(goalConsecutiveCount: 7, intervalDays: 2),
        ],
      ),
      CalendarDate(year: 2026, month: 10, day: 15),
    );
  });

  test('occurrences stay on the start date plus multiples of the interval', () {
    final CalendarDate start = CalendarDate(year: 2026, month: 10, day: 15);
    expect(
      scheduledDatesThrough(
        startOn: start,
        interval: ActionInterval(days: 2),
        from: start,
        through: CalendarDate(year: 2026, month: 10, day: 21),
      ),
      <CalendarDate>[
        CalendarDate(year: 2026, month: 10, day: 15),
        CalendarDate(year: 2026, month: 10, day: 17),
        CalendarDate(year: 2026, month: 10, day: 19),
        CalendarDate(year: 2026, month: 10, day: 21),
      ],
    );
    expect(
      firstScheduledOnOrAfter(
        startOn: start,
        interval: ActionInterval(days: 2),
        from: CalendarDate(year: 2026, month: 10, day: 16),
      ),
      CalendarDate(year: 2026, month: 10, day: 17),
    );
    expect(
      scheduledDatesThrough(
        startOn: start,
        interval: ActionInterval(),
        from: CalendarDate(year: 2026, month: 10, day: 20),
        through: CalendarDate(year: 2026, month: 10, day: 16),
      ),
      isEmpty,
    );
  });

  test('deadline is the belonging day 24:00 plus duration, in the zone', () {
    final CalendarDate day = CalendarDate(year: 2026, month: 10, day: 15);
    expect(
      deadlineUtc(
        executedOn: day,
        definition: textDefinition(),
        utcOffset: tokyo,
      ),
      DateTime.utc(2026, 10, 15, 15),
    );
    expect(
      deadlineUtc(
        executedOn: day,
        definition: timedDefinition(),
        utcOffset: tokyo,
      ),
      DateTime.utc(2026, 10, 15, 15, 30),
    );
    expect(
      deadlineUtc(
        executedOn: day,
        definition: timedDefinition(start: clock(23, 30), end: clock(0, 30)),
        utcOffset: tokyo,
      ),
      DateTime.utc(2026, 10, 15, 16),
    );

    final DateTime justBefore = DateTime.utc(2026, 10, 15, 15, 29);
    final DateTime atDeadline = DateTime.utc(2026, 10, 15, 15, 30);
    expect(
      isPastDeadline(
        executedOn: day,
        definition: timedDefinition(),
        nowUtc: justBefore,
        utcOffset: tokyo,
      ),
      isFalse,
    );
    expect(
      isPastDeadline(
        executedOn: day,
        definition: timedDefinition(),
        nowUtc: atDeadline,
        utcOffset: tokyo,
      ),
      isTrue,
    );
  });

  test('timed windows overlap by a minute, and text actions stay outside', () {
    final CalendarDate start = CalendarDate(year: 2026, month: 10, day: 15);
    final TimedSchedule morning = _schedule(
      id: 1,
      start: start,
      from: clock(9),
      to: clock(9, 30),
    );
    final TimedSchedule touching = _schedule(
      id: 2,
      start: start,
      from: clock(9, 30),
      to: clock(10),
    );
    final TimedSchedule oneMinute = _schedule(
      id: 3,
      start: start,
      from: clock(9, 29),
      to: clock(10),
    );

    expect(schedulesOverlap(morning, touching), isFalse);
    expect(schedulesOverlap(morning, oneMinute), isTrue);
    expect(schedulesOverlap(morning, morning), isFalse);
    expect(
      timedScheduleOf(
        actionId: 9,
        startOn: start,
        definition: textDefinition(),
      ),
      isNull,
    );

    final TimedSchedule otherPhase = _schedule(
      id: 4,
      start: CalendarDate(year: 2026, month: 10, day: 16),
      days: 2,
      from: clock(9),
      to: clock(9, 30),
    );
    final TimedSchedule everyOther = TimedSchedule(
      actionId: 1,
      startOn: start,
      interval: ActionInterval(days: 2),
      timeRange: morning.timeRange,
    );
    expect(schedulesOverlap(everyOther, otherPhase), isFalse);

    final TimedSchedule everyThird = _schedule(
      id: 5,
      start: start,
      days: 3,
      from: clock(9),
      to: clock(9, 30),
    );
    expect(schedulesOverlap(everyOther, everyThird), isTrue);

    final TimedSchedule overnight = _schedule(
      id: 6,
      start: start,
      from: clock(23, 30),
      to: clock(0, 30),
    );
    final TimedSchedule afterMidnight = _schedule(
      id: 7,
      start: start,
      from: clock(0),
      to: clock(0, 20),
    );
    expect(schedulesOverlap(overnight, afterMidnight), isTrue);
    expect(
      schedulesOverlap(
        _schedule(id: 8, start: start, from: clock(23, 30), to: clock(0)),
        afterMidnight,
      ),
      isFalse,
    );
  });

  test('candidate starts keep the same length and avoid blocked minutes', () {
    final CalendarDate start = CalendarDate(year: 2026, month: 10, day: 15);
    final TimedSchedule proposed = _schedule(
      id: 1,
      start: start,
      from: clock(9),
      to: clock(9, 30),
    );
    final TimedSchedule blocker = _schedule(
      id: 2,
      start: start,
      from: clock(9),
      to: clock(9, 30),
    );
    final ScheduleConflict conflict = evaluateScheduleConflict(
      proposed: proposed,
      others: <TimedSchedule>[blocker],
    );
    expect(conflict.overlaps, isTrue);
    expect(conflict.candidateStarts, isNot(contains(clock(9))));
    expect(conflict.candidateStarts, hasLength(3));
    for (final ClockTime candidate in conflict.candidateStarts) {
      final int endMinute = candidate.minutesFromMidnight + 30;
      final ClockTime end = endMinute < 24 * 60
          ? clockFromMinutes(endMinute)
          : clockFromMinutes(endMinute - 24 * 60);
      expect(
        schedulesOverlap(
          TimedSchedule(
            actionId: 1,
            startOn: start,
            interval: ActionInterval(),
            timeRange: ActionTimeRange(start: candidate, end: end),
          ),
          blocker,
        ),
        isFalse,
      );
    }

    final TimedSchedule ownTime = _schedule(
      id: 1,
      start: start,
      from: clock(9),
      to: clock(9, 30),
    );
    expect(
      evaluateScheduleConflict(
        proposed: proposed,
        others: <TimedSchedule>[ownTime],
      ).overlaps,
      isFalse,
    );

    final ScheduleConflict covered = evaluateScheduleConflict(
      proposed: proposed,
      others: <TimedSchedule>[
        _schedule(id: 2, start: start, from: clock(0), to: clock(12)),
        _schedule(id: 3, start: start, from: clock(12), to: clock(0)),
      ],
    );
    expect(covered.overlaps, isTrue);
    expect(covered.candidateStarts, isEmpty);
  });
}

TimedSchedule _schedule({
  required int id,
  required CalendarDate start,
  required ClockTime from,
  required ClockTime to,
  int days = 1,
}) {
  return TimedSchedule(
    actionId: id,
    startOn: start,
    interval: ActionInterval(days: days),
    timeRange: ActionTimeRange(start: from, end: to),
  );
}
