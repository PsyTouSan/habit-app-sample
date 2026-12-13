import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import '../domain/support/fixtures.dart';

void main() {
  const HomeBoardBuilder builder = HomeBoardBuilder();
  const SessionRules sessions = SessionRules();
  const Duration offset = Duration.zero;

  test('greeting follows the wall-clock hour', () {
    expect(
      builder.greetingAt(DateTime.utc(2026, 10, 16)),
      GreetingPeriod.evening,
    );
    expect(
      builder.greetingAt(DateTime.utc(2026, 10, 16, 7)),
      GreetingPeriod.morning,
    );
    expect(
      builder.greetingAt(DateTime.utc(2026, 10, 16, 15)),
      GreetingPeriod.afternoon,
    );
  });

  test('home cards show the calculated current state', () {
    final MainTarget target = _stepped();
    final HomeBoard board = builder.build(
      targets: <MainTarget>[target],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16, 20, 0),
      utcOffset: offset,
    );

    expect(board.greeting, GreetingPeriod.evening);
    expect(board.cards, hasLength(1));
    final HomeTargetCard card = board.cards.single;
    expect(card.vision, '本を読み終える');
    expect(card.currentSubTargetVision, '章を終える');
    expect(card.achievementRatio.numerator, 6);
    expect(card.achievementRatio.denominator, 18);
    expect(card.consecutiveCount.value, 0);
    expect(card.stage.value, 2);
    expect(card.stageCount, 3);
    expect(card.nextActionName, '1ページ読む');
    expect(card.nextScheduledOn, CalendarDate(year: 2026, month: 10, day: 16));
    expect(card.nextStartTime, clock(9));
  });

  test('home streak keeps completions from earlier sections', () {
    const SessionRules rules = SessionRules();
    final ActionDefinition definition = timedDefinition();
    CalendarDate day(int value) =>
        CalendarDate(year: 2026, month: 10, day: value);
    ScheduledSession completed(int id, int sectionId, int actionId, int value) {
      return rules.markCompleted(
        rules.project(
          id: id,
          userId: 1,
          sectionId: sectionId,
          actionId: actionId,
          definition: definition,
          executedOn: day(value),
        ),
        path: ActionCompletionPath.app,
      );
    }

    final HomeBoard board = builder.build(
      targets: <MainTarget>[_stepped()],
      sessions: <ScheduledSession>[
        completed(1, 1, 1, 10),
        completed(2, 1, 1, 11),
        completed(3, 1, 1, 12),
        completed(4, 1, 1, 13),
        completed(5, 2, 2, 14),
        completed(6, 2, 2, 15),
      ],
      now: DateTime.utc(2026, 10, 16, 8),
      utcOffset: offset,
    );

    expect(board.cards.single.consecutiveCount.value, 6);
    expect(board.cards.single.achievementRatio.numerator, 6);
  });

  test('upcoming keeps today even after the start time', () {
    final HomeBoard board = builder.build(
      targets: <MainTarget>[sampleMainTarget()],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16, 15),
      utcOffset: offset,
    );

    expect(board.upcoming, isNotNull);
    expect(board.upcoming!.actionName, '1ページ読む');
    expect(
      board.upcoming!.scheduledOn,
      CalendarDate(year: 2026, month: 10, day: 16),
    );
    expect(board.upcoming!.startTime, clock(9));
  });

  test('upcoming prefers the earliest day, then the earliest clock time', () {
    final MainTarget later = sampleMainTarget();
    final MainTarget sooner = MainTarget(
      id: 2,
      userId: 1,
      vision: '歩く',
      subTargets: const <SubTarget>[],
      sections: <Section>[
        sampleFinalSection(
          id: 11,
          actionId: 11,
          definition: timedDefinition(start: clock(6), end: clock(6, 15)),
        ),
      ],
      status: TargetStatus.inProgress,
    );
    final HomeBoard board = builder.build(
      targets: <MainTarget>[later, sooner],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16),
      utcOffset: offset,
    );

    expect(board.upcoming!.mainTargetId, 2);
    expect(board.upcoming!.startTime, clock(6));
  });

  test('a completed occurrence moves the next action forward', () {
    final MainTarget target = sampleMainTarget();
    final Section section = target.sections.single;
    final ScheduledSession done = sessions.markCompleted(
      sessions.project(
        id: 4,
        userId: 1,
        sectionId: section.id,
        actionId: section.action.id,
        definition: section.action.definition,
        executedOn: CalendarDate(year: 2026, month: 10, day: 16),
      ),
      path: ActionCompletionPath.app,
    );
    final HomeBoard board = builder.build(
      targets: <MainTarget>[target],
      sessions: <ScheduledSession>[done],
      now: DateTime.utc(2026, 10, 16, 15),
      utcOffset: offset,
    );

    expect(
      board.cards.single.nextScheduledOn,
      CalendarDate(year: 2026, month: 10, day: 17),
    );
    expect(
      board.upcoming!.scheduledOn,
      CalendarDate(year: 2026, month: 10, day: 17),
    );
  });

  test('text-only actions come after timed ones on the same day', () {
    final MainTarget timed = sampleMainTarget();
    final MainTarget walking = MainTarget(
      id: 2,
      userId: 1,
      vision: '歩く',
      subTargets: const <SubTarget>[],
      sections: <Section>[
        sampleFinalSection(id: 11, actionId: 11, definition: textDefinition()),
      ],
      status: TargetStatus.inProgress,
    );
    final HomeBoard board = builder.build(
      targets: <MainTarget>[walking, timed],
      sessions: const <ScheduledSession>[],
      now: DateTime.utc(2026, 10, 16),
      utcOffset: offset,
    );

    expect(board.upcoming!.mainTargetId, 1);
    expect(board.upcoming!.startTime, clock(9));
    expect(board.cards.first.nextStartText, '家を出たら');
  });

  test('a completed session on a projected day is one of one', () {
    final MainTarget target = sampleMainTarget();
    final Section section = target.sections.single;
    final CalendarDate day = CalendarDate(year: 2026, month: 10, day: 16);
    final ScheduledSession done = sessions.markCompleted(
      sessions.project(
        id: 1,
        userId: 1,
        sectionId: section.id,
        actionId: section.action.id,
        definition: section.action.definition,
        executedOn: day,
      ),
      path: ActionCompletionPath.app,
    );
    final DetailMonth month = builder.monthOf(
      target: target,
      sessions: <ScheduledSession>[done],
      year: 2026,
      month: 10,
    );

    expect(month.days, hasLength(31));
    final DayProgress fifteenth = month.days[14];
    expect(fifteenth.scheduled, 1);
    expect(fifteenth.completed, 0);
    expect(fifteenth.actions, hasLength(1));
    final DayProgress sixteenth = month.days[15];
    expect(sixteenth.scheduled, 1);
    expect(sixteenth.completed, 1);
    expect(sixteenth.actions.single.name, '1ページ読む');
    expect(sixteenth.actions.single.status, ScheduledActionStatus.completed);
  });

  test('saved sessions off the projection still count once', () {
    final MainTarget target = _stepped();
    final Section first = target.sections.first;
    final CalendarDate extraDay = CalendarDate(year: 2026, month: 10, day: 10);
    final ScheduledSession extra = sessions.markCompleted(
      sessions.project(
        id: 8,
        userId: 1,
        sectionId: first.id,
        actionId: first.action.id,
        definition: first.action.definition,
        executedOn: extraDay,
      ),
      path: ActionCompletionPath.review,
    );
    final Section active = target.sections[1];
    final CalendarDate projected = CalendarDate(year: 2026, month: 10, day: 16);
    final ScheduledSession overlap = sessions.markCompleted(
      sessions.project(
        id: 9,
        userId: 1,
        sectionId: active.id,
        actionId: active.action.id,
        definition: active.action.definition,
        executedOn: projected,
      ),
      path: ActionCompletionPath.app,
    );
    final DetailMonth month = builder.monthOf(
      target: target,
      sessions: <ScheduledSession>[extra, overlap],
      year: 2026,
      month: 10,
    );

    final DayProgress tenth = month.days[9];
    expect(tenth.scheduled, 1);
    expect(tenth.completed, 1);
    expect(tenth.actions.single.name, '1ページ読む');

    final DayProgress sixteenth = month.days[15];
    expect(sixteenth.scheduled, 1);
    expect(sixteenth.completed, 1);
    expect(sixteenth.actions, hasLength(1));

    final DayProgress firstOfMonth = month.days.first;
    expect(firstOfMonth.scheduled, 0);
    expect(firstOfMonth.completed, 0);
    expect(firstOfMonth.actions, isEmpty);
  });

  test('calendar month adds both targets on the same day', () {
    final MainTarget reading = sampleMainTarget();
    final MainTarget walking = MainTarget(
      id: 2,
      userId: 1,
      vision: '歩く',
      subTargets: const <SubTarget>[],
      sections: <Section>[
        sampleFinalSection(
          id: 11,
          actionId: 11,
          definition: textDefinition().copyWith(content: '散歩'),
        ),
      ],
      status: TargetStatus.inProgress,
    );
    final Section readingSection = reading.sections.single;
    final CalendarDate day = CalendarDate(year: 2026, month: 10, day: 16);
    final ScheduledSession done = sessions.markCompleted(
      sessions.project(
        id: 4,
        userId: 1,
        sectionId: readingSection.id,
        actionId: readingSection.action.id,
        definition: readingSection.action.definition,
        executedOn: day,
      ),
      path: ActionCompletionPath.review,
    );
    final DetailMonth month = builder.calendarMonth(
      targets: <MainTarget>[reading, walking],
      sessions: <ScheduledSession>[done],
      year: 2026,
      month: 10,
    );

    final DayProgress sixteenth = month.days[15];
    expect(sixteenth.scheduled, 2);
    expect(sixteenth.completed, 1);
    expect(sixteenth.actions, hasLength(2));
    expect(
      sixteenth.actions.map((DayActionRow action) => action.name),
      containsAll(<String>['1ページ読む', '散歩']),
    );
    expect(
      sixteenth.actions
          .singleWhere((DayActionRow action) => action.name == '1ページ読む')
          .sessionId,
      4,
    );
    expect(
      sixteenth.actions
          .singleWhere((DayActionRow action) => action.name == '散歩')
          .sessionId,
      isNull,
    );
  });

  test('a frequency change keeps the past month as it was', () {
    final MainTarget base = sampleMainTarget();
    final Section section = base.sections.single;
    final MainTarget target = base.copyWith(
      sections: <Section>[
        section.copyWith(
          action: section.action.copyWith(
            startOn: CalendarDate(year: 2026, month: 10, day: 1),
          ),
        ),
      ],
    );
    final List<ScheduledSession> october = <ScheduledSession>[
      for (int day = 1; day <= 31; day++)
        sessions.markCompleted(
          sessions.project(
            id: day,
            userId: 1,
            sectionId: section.id,
            actionId: section.action.id,
            definition: section.action.definition,
            executedOn: CalendarDate(year: 2026, month: 10, day: day),
          ),
          path: ActionCompletionPath.app,
        ),
    ];
    final DetailMonth before = builder.monthOf(
      target: target,
      sessions: october,
      year: 2026,
      month: 10,
    );

    final MainTarget revised = const ActionRevisionPolicy()
        .revise(
          target,
          actionId: section.action.id,
          revision: ActionRevision(
            definition: section.action.definition.copyWith(
              interval: ActionInterval(days: 2),
            ),
            goalConsecutiveCount: section.goalConsecutiveCount!,
          ),
          today: CalendarDate(year: 2026, month: 11, day: 1),
        )
        .mainTarget;
    final DetailMonth after = builder.monthOf(
      target: revised,
      sessions: october,
      year: 2026,
      month: 10,
    );

    int scheduled(DetailMonth month) =>
        month.days.fold(0, (int sum, DayProgress day) => sum + day.scheduled);
    int completed(DetailMonth month) =>
        month.days.fold(0, (int sum, DayProgress day) => sum + day.completed);
    expect(scheduled(after), scheduled(before));
    expect(completed(after), completed(before));
    expect(scheduled(after), 31);
  });

  test('sub target rows follow destination status', () {
    final List<SubTargetRow> rows = builder.subTargetRows(_stepped());
    expect(rows, hasLength(3));
    expect(rows[0].status, TargetStatus.completed);
    expect(rows[0].vision, '1ページ');
    expect(rows[0].actionContent, '1ページ読む');
    expect(rows[0].isMainTarget, isFalse);
    expect(rows[1].status, TargetStatus.inProgress);
    expect(rows[1].goalConsecutiveCount, 7);
    expect(rows[2].isMainTarget, isTrue);
    expect(rows[2].id, 3);
    expect(rows[2].vision, '本を読み終える');
    expect(rows[2].status, TargetStatus.incomplete);
    expect(rows[2].actionId, 3);
    expect(rows[2].goalConsecutiveCount, 7);
  });

  test('a sub target without a vision keeps its action content', () {
    final MainTarget target = MainTarget(
      id: 4,
      userId: 1,
      vision: '本を読み終える',
      subTargets: <SubTarget>[SubTarget(id: 10, goalConsecutiveCount: 4)],
      sections: <Section>[
        Section.towardSubTarget(
          id: 1,
          stage: Stage(value: 1),
          destinationSubTargetId: 10,
          action: sampleAction(
            id: 1,
            definition: timedDefinition().copyWith(content: '音読する'),
          ),
          status: TargetStatus.inProgress,
        ),
        sampleFinalSection(
          id: 2,
          stage: 2,
          actionId: 2,
          status: TargetStatus.incomplete,
        ),
      ],
      status: TargetStatus.inProgress,
    );

    final List<SubTargetRow> rows = builder.subTargetRows(target);

    expect(rows, hasLength(2));
    expect(rows[0].vision, isNull);
    expect(rows[0].actionContent, '音読する');
    expect(rows[1].isMainTarget, isTrue);
    expect(rows[1].actionContent, '1ページ読む');
  });
}

MainTarget _stepped() {
  return MainTarget(
    id: 3,
    userId: 1,
    vision: '本を読み終える',
    subTargets: <SubTarget>[
      SubTarget(id: 10, vision: '1ページ', goalConsecutiveCount: 4),
      SubTarget(id: 11, vision: '章を終える', goalConsecutiveCount: 7),
    ],
    sections: <Section>[
      Section.towardSubTarget(
        id: 1,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        action: sampleAction(id: 1),
        consecutiveCount: ConsecutiveCount(value: 4),
        status: TargetStatus.completed,
      ),
      Section.towardSubTarget(
        id: 2,
        stage: Stage(value: 2),
        destinationSubTargetId: 11,
        action: sampleAction(id: 2),
        consecutiveCount: ConsecutiveCount(value: 2),
        status: TargetStatus.inProgress,
      ),
      sampleFinalSection(
        id: 3,
        stage: 3,
        actionId: 3,
        status: TargetStatus.incomplete,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}
