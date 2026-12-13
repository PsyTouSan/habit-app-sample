import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

void main() {
  const AchievementCalculator calculator = AchievementCalculator();
  const SessionRules sessions = SessionRules();

  test('section count is one more than subtargets, and stage 1 starts', () {
    final MainTarget alone = composeMainTarget(
      id: 1,
      userId: 1,
      vision: '毎日読む',
      subTargets: const <SubTarget>[],
      sectionsInStageOrder: <SectionDraft>[
        SectionDraft(sectionId: 1, action: sampleAction()),
      ],
    );
    expect(alone.sections, hasLength(1));
    expect(alone.sections.single.isFinal, isTrue);
    expect(alone.sections.single.stage.value, 1);
    expect(alone.sections.single.status, TargetStatus.inProgress);
    expect(alone.sections.single.goalConsecutiveCount, 7);

    final MainTarget stepped = composeMainTarget(
      id: 2,
      userId: 1,
      vision: '本を読み終える',
      subTargets: <SubTarget>[
        SubTarget(id: 10, vision: '1章', goalConsecutiveCount: 4),
        SubTarget(id: 11, vision: '2章', goalConsecutiveCount: 5),
      ],
      sectionsInStageOrder: <SectionDraft>[
        SectionDraft(sectionId: 1, action: sampleAction(id: 1)),
        SectionDraft(sectionId: 2, action: sampleAction(id: 2)),
        SectionDraft(sectionId: 3, action: sampleAction(id: 3)),
      ],
    );
    expect(
      stepped.sections.map((Section section) => section.stage.value),
      <int>[1, 2, 3],
    );
    expect(stepped.sections[0].destinationSubTargetId, 10);
    expect(stepped.sections[1].destinationSubTargetId, 11);
    expect(stepped.sections[2].isFinal, isTrue);
    expect(stepped.sections[0].status, TargetStatus.inProgress);
    expect(stepped.sections[1].status, TargetStatus.incomplete);
    expect(stepped.sections[2].status, TargetStatus.incomplete);
    expect(
      () => composeMainTarget(
        id: 3,
        userId: 1,
        vision: '足りない',
        subTargets: <SubTarget>[SubTarget(id: 10)],
        sectionsInStageOrder: <SectionDraft>[
          SectionDraft(sectionId: 1, action: sampleAction()),
        ],
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('achievement sums every section N and caps the numerator', () {
    final MainTarget fresh = composeMainTarget(
      id: 1,
      userId: 1,
      vision: '毎日読む',
      subTargets: <SubTarget>[SubTarget(id: 10, goalConsecutiveCount: 4)],
      sectionsInStageOrder: <SectionDraft>[
        SectionDraft(sectionId: 1, action: sampleAction(id: 1)),
        SectionDraft(
          sectionId: 2,
          action: sampleAction(id: 2),
          goalConsecutiveCount: 9,
        ),
      ],
    );
    final AchievementRatio zero = calculator.ratioOf(fresh);
    expect(zero.numerator, 0);
    expect(zero.denominator, 13);
    expect(calculator.currentStateOf(fresh).stage.value, 1);

    final MainTarget none = composeMainTarget(
      id: 2,
      userId: 1,
      vision: '毎日読む',
      subTargets: const <SubTarget>[],
      sectionsInStageOrder: <SectionDraft>[
        SectionDraft(sectionId: 1, action: sampleAction()),
      ],
    );
    final AchievementRatio empty = calculator.ratioOf(none);
    expect(empty.numerator, 0);
    expect(empty.denominator, 7);
    expect(empty.fraction, 0);

    final MainTarget mixed = MainTarget(
      id: 3,
      userId: 1,
      vision: '本を読み終える',
      subTargets: <SubTarget>[
        SubTarget(id: 10, goalConsecutiveCount: 4),
        SubTarget(id: 11, goalConsecutiveCount: 5),
      ],
      sections: <Section>[
        Section.towardSubTarget(
          id: 1,
          stage: Stage(value: 1),
          destinationSubTargetId: 10,
          action: sampleAction(id: 1),
          consecutiveCount: ConsecutiveCount(value: 2),
          status: TargetStatus.completed,
        ),
        Section.towardSubTarget(
          id: 2,
          stage: Stage(value: 2),
          destinationSubTargetId: 11,
          action: sampleAction(id: 2),
          consecutiveCount: ConsecutiveCount(value: 9),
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
    final AchievementRatio ratio = calculator.ratioOf(mixed);
    expect(mixed.sections.first.destinationAchieved, isTrue);
    expect(ratio.numerator, 9);
    expect(ratio.denominator, 16);
    final CurrentState state = calculator.currentStateOf(mixed);
    expect(state.stage.value, 2);
    expect(state.consecutiveCount.value, 9);
    expect(state.achievementRatio, ratio);
  });

  test('daily achievement is completed sessions over that day only', () {
    final CalendarDate day = sampleDate();
    final CalendarDate next = CalendarDate(year: 2026, month: 10, day: 16);
    final ActionDefinition definition = timedDefinition();
    final ScheduledSession done = sessions.markCompleted(
      sessions.project(
        id: 1,
        userId: 1,
        sectionId: 1,
        actionId: 1,
        definition: definition,
        executedOn: day,
      ),
      path: ActionCompletionPath.app,
    );
    final ScheduledSession missed = sessions.project(
      id: 2,
      userId: 1,
      sectionId: 2,
      actionId: 2,
      definition: definition,
      executedOn: day,
    );
    final ScheduledSession later = sessions.markCompleted(
      sessions.project(
        id: 3,
        userId: 1,
        sectionId: 1,
        actionId: 1,
        definition: definition,
        executedOn: next,
      ),
      path: ActionCompletionPath.review,
    );

    final DailyAchievement today = calculator.dailyOf(<ScheduledSession>[
      done,
      missed,
      later,
    ], day);
    expect(today.completed, 1);
    expect(today.scheduled, 2);
    expect(today.fraction, 0.5);

    final DailyAchievement empty = calculator.dailyOf(<ScheduledSession>[
      done,
    ], CalendarDate(year: 2026, month: 10, day: 1));
    expect(empty.scheduled, 0);
    expect(empty.fraction, 0);
  });

  test('running streak continues across sections until misses exceed allowance', () {
    final ActionDefinition definition = timedDefinition();
    final MainTarget target = MainTarget(
      id: 1,
      userId: 1,
      vision: '本を読み終える',
      subTargets: <SubTarget>[
        SubTarget(id: 10, goalConsecutiveCount: 2),
        SubTarget(id: 11, goalConsecutiveCount: 5),
      ],
      sections: <Section>[
        Section.towardSubTarget(
          id: 1,
          stage: Stage(value: 1),
          destinationSubTargetId: 10,
          action: sampleAction(id: 1, definition: definition),
          consecutiveCount: ConsecutiveCount(value: 2),
          status: TargetStatus.completed,
        ),
        Section.towardSubTarget(
          id: 2,
          stage: Stage(value: 2),
          destinationSubTargetId: 11,
          action: sampleAction(id: 2, definition: definition),
          consecutiveCount: ConsecutiveCount(value: 2),
          status: TargetStatus.inProgress,
        ),
        sampleFinalSection(
          id: 3,
          stage: 3,
          actionId: 3,
          definition: definition,
          status: TargetStatus.incomplete,
        ),
      ],
      status: TargetStatus.inProgress,
    );
    CalendarDate day(int value) =>
        CalendarDate(year: 2026, month: 10, day: value);
    ScheduledSession completed(int id, int sectionId, int actionId, int value) {
      return sessions.markCompleted(
        sessions.project(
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

    ScheduledSession missed(int id, int sectionId, int actionId, int value) {
      return sessions.project(
        id: id,
        userId: 1,
        sectionId: sectionId,
        actionId: actionId,
        definition: definition,
        executedOn: day(value),
      );
    }

    final List<ScheduledSession> kept = <ScheduledSession>[
      completed(1, 1, 1, 10),
      completed(2, 1, 1, 11),
      completed(3, 2, 2, 12),
      completed(4, 2, 2, 13),
    ];
    expect(
      calculator.runningStreakOf(
        target,
        sessions: kept,
        nowUtc: DateTime.utc(2026, 10, 14, 8),
        utcOffset: Duration.zero,
      ),
      4,
    );

    final List<ScheduledSession> tolerated = <ScheduledSession>[
      ...kept,
      missed(5, 2, 2, 14),
    ];
    expect(
      calculator.runningStreakOf(
        target,
        sessions: tolerated,
        nowUtc: DateTime.utc(2026, 10, 15, 8),
        utcOffset: Duration.zero,
      ),
      4,
    );

    final List<ScheduledSession> broken = <ScheduledSession>[
      ...tolerated,
      missed(6, 2, 2, 15),
    ];
    expect(
      calculator.runningStreakOf(
        target,
        sessions: broken,
        nowUtc: DateTime.utc(2026, 10, 16),
        utcOffset: Duration.zero,
      ),
      0,
    );
  });
}
