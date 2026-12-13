import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/features/user/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

void main() {
  test('user rejects a blank timezone and a non-positive id', () {
    expect(User(id: 1, timezone: ' Asia/Tokyo ').timezone, 'Asia/Tokyo');
    expect(
      () => User(id: 0, timezone: 'UTC'),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => User(id: 1, timezone: ' '),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () =>
          User(id: 1, timezone: 'Asia/Tokyo').copyWith(timezone: 'Not A Zone'),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('subtarget goal defaults to 7 and vision may be omitted', () {
    final SubTarget subTarget = SubTarget(id: 1);
    expect(subTarget.goalConsecutiveCount, defaultGoalConsecutiveCount);
    expect(subTarget.vision, isNull);
    expect(
      () => SubTarget(id: 1, goalConsecutiveCount: 0),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => SubTarget(id: 1, vision: '  '),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('section keeps the goal on the final section only', () {
    final Section finalSection = sampleFinalSection();
    expect(finalSection.isFinal, isTrue);
    expect(finalSection.goalConsecutiveCount, 7);
    expect(finalSection.allowedMissCount.value, 1);

    final Section towardSubTarget = Section.towardSubTarget(
      id: 1,
      stage: Stage(value: 1),
      destinationSubTargetId: 10,
      action: sampleAction(),
      status: TargetStatus.inProgress,
    );
    expect(towardSubTarget.goalConsecutiveCount, isNull);
  });

  test('a section cannot carry both a destination and a goal', () {
    expect(
      () => Section(
        id: 1,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        goalConsecutiveCount: 7,
        action: sampleAction(),
        consecutiveCount: ConsecutiveCount(),
        accumulatedMissCount: AccumulatedMissCount(),
        allowedMissCount: AllowedMissCount(),
        lowestStageReliefCount: 0,
        status: TargetStatus.inProgress,
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('a closed higher stage keeps its relief count', () {
    final Section closed = Section.towardSubTarget(
      id: 1,
      stage: Stage(value: 2),
      destinationSubTargetId: 10,
      action: sampleAction(),
      lowestStageReliefCount: 1,
      status: TargetStatus.incomplete,
    );
    expect(closed.stage.value, 2);
    expect(closed.status, TargetStatus.incomplete);
    expect(closed.lowestStageReliefCount, 1);
  });

  test('relief count on a section is zero or more', () {
    expect(
      () => Section.towardSubTarget(
        id: 1,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        action: sampleAction(),
        lowestStageReliefCount: -1,
        status: TargetStatus.inProgress,
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('accumulated misses stay within the allowance', () {
    final Section finalSection = sampleFinalSection();
    expect(
      () => finalSection.copyWith(
        accumulatedMissCount: AccumulatedMissCount(value: 2),
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test(
    'action reminder belongs to that action and only when notifications are on',
    () {
      final ReminderNotification reminder = ReminderNotification(
        id: 5,
        actionId: 1,
        title: '読む時間',
        body: '1ページ',
        notifyAt: DateTime(2026, 10, 15, 8, 30),
      );
      final Action action = sampleAction(
        definition: timedDefinition(
          notificationEnabled: true,
          remindLeadTime: RemindLeadTime(),
        ),
        reminder: reminder,
      );
      expect(action.reminder, reminder);

      expect(
        () => sampleAction(reminder: reminder),
        throwsA(isA<DomainInvariantException>()),
      );
      expect(
        () => action.copyWith(reminder: reminder.copyWith(actionId: 2)),
        throwsA(isA<DomainInvariantException>()),
      );
      expect(
        () => ReminderNotification(
          id: 5,
          actionId: 1,
          title: ' ',
          body: '本文',
          notifyAt: DateTime(2026, 10, 15, 8, 30),
        ),
        throwsA(isA<DomainInvariantException>()),
      );
    },
  );

  test('main target sections are one more than its subtargets', () {
    final MainTarget alone = sampleMainTarget();
    expect(alone.sections, hasLength(1));
    expect(alone.sections.single.stage.value, 1);
    expect(
      () => alone.subTargets.add(SubTarget(id: 2)),
      throwsUnsupportedError,
    );

    final SubTarget first = SubTarget(id: 10, vision: '1章');
    final SubTarget second = SubTarget(id: 11, vision: '2章');
    final MainTarget withSteps = MainTarget(
      id: 2,
      userId: 1,
      vision: '本を読み終える',
      subTargets: <SubTarget>[first, second],
      sections: <Section>[
        Section.towardSubTarget(
          id: 1,
          stage: Stage(value: 1),
          destinationSubTargetId: 10,
          action: sampleAction(id: 1),
          status: TargetStatus.completed,
        ),
        Section.towardSubTarget(
          id: 2,
          stage: Stage(value: 2),
          destinationSubTargetId: 11,
          action: sampleAction(id: 2),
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
    expect(withSteps.subTargets, hasLength(2));
    expect(withSteps.copyWith(vision: '本を読み終える'), withSteps);

    expect(
      () => alone.copyWith(sections: <Section>[]),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => withSteps.copyWith(
        sections: <Section>[
          ...withSteps.sections,
          sampleFinalSection(id: 4, stage: 4, actionId: 4),
        ],
      ),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => withSteps.copyWith(
        sections: <Section>[
          withSteps.sections[0].copyWith(status: TargetStatus.inProgress),
          withSteps.sections[1],
          withSteps.sections[2],
        ],
      ),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => MainTarget(
        id: 3,
        userId: 1,
        vision: '重複',
        subTargets: <SubTarget>[SubTarget(id: 10), SubTarget(id: 10)],
        sections: <Section>[
          Section.towardSubTarget(
            id: 1,
            stage: Stage(value: 1),
            destinationSubTargetId: 10,
            action: sampleAction(id: 1),
            status: TargetStatus.inProgress,
          ),
          Section.towardSubTarget(
            id: 2,
            stage: Stage(value: 2),
            destinationSubTargetId: 10,
            action: sampleAction(id: 2),
            status: TargetStatus.incomplete,
          ),
          sampleFinalSection(
            id: 3,
            stage: 3,
            actionId: 3,
            status: TargetStatus.incomplete,
          ),
        ],
        status: TargetStatus.inProgress,
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('current state rejects an inconsistent snapshot', () {
    final CurrentState state = CurrentState(
      mainTargetId: 1,
      consecutiveCount: ConsecutiveCount(value: 2),
      stage: Stage(value: 1),
      achievementRatio: AchievementRatio(numerator: 2, denominator: 7),
    );
    expect(state.copyWith(), state);
    expect(
      () => state.copyWith(mainTargetId: 0),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('every relief kind can suggest a lower hurdle', () {
    final ReliefResult loweredGoal = ReliefResult.lowerGoal(
      nextGoalConsecutiveCount: 6,
      suggestLowerHurdle: true,
    );
    expect(loweredGoal.kind, ReliefKind.lowerGoal);
    expect(loweredGoal.nextGoalConsecutiveCount, 6);
    expect(loweredGoal.nextStage, isNull);
    expect(loweredGoal.suggestLowerHurdle, isTrue);

    final ReliefResult loweredStage = ReliefResult.lowerStage(
      nextStage: Stage(value: 1),
      suggestLowerHurdle: true,
    );
    expect(loweredStage.kind, ReliefKind.lowerStage);
    expect(loweredStage.nextStage?.value, 1);
    expect(loweredStage.nextGoalConsecutiveCount, isNull);
    expect(loweredStage.suggestLowerHurdle, isTrue);

    final ReliefResult continued = ReliefResult.continueSameAction(
      suggestLowerHurdle: true,
    );
    expect(continued.kind, ReliefKind.continueSameAction);
    expect(continued.nextGoalConsecutiveCount, isNull);
    expect(continued.nextStage, isNull);
    expect(continued.suggestLowerHurdle, isTrue);
  });

  test('lowering a goal needs a positive next count and no stage', () {
    expect(
      () => ReliefResult.lowerGoal(nextGoalConsecutiveCount: 0),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => ReliefResult(
        kind: ReliefKind.lowerGoal,
        nextGoalConsecutiveCount: 6,
        nextStage: Stage(value: 1),
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('lowering a stage needs the next stage and no goal', () {
    expect(
      () => ReliefResult(kind: ReliefKind.lowerStage),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => ReliefResult(
        kind: ReliefKind.lowerStage,
        nextStage: Stage(value: 1),
        nextGoalConsecutiveCount: 6,
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('continuing the same action carries only the suggestion', () {
    expect(
      () => ReliefResult(
        kind: ReliefKind.continueSameAction,
        nextStage: Stage(value: 1),
      ),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => ReliefResult(
        kind: ReliefKind.continueSameAction,
        nextGoalConsecutiveCount: 6,
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('scheduled session keeps its copied definition and completion path', () {
    final ActionDefinition definition = timedDefinition();
    final ScheduledSession planned = ScheduledSession(
      id: 1,
      userId: 1,
      sectionId: 1,
      actionId: 1,
      definition: definition,
      executedOn: sampleDate(),
      startTime: clock(9),
      completionTime: clock(9, 30),
      status: ScheduledActionStatus.incomplete,
    );
    expect(planned.completionPath, isNull);

    final ScheduledSession started = planned.copyWith(
      status: ScheduledActionStatus.started,
    );
    expect(started.status, ScheduledActionStatus.started);

    final ScheduledSession completed = started.copyWith(
      status: ScheduledActionStatus.completed,
      completionPath: ActionCompletionPath.review,
    );
    expect(completed.completionPath, ActionCompletionPath.review);

    final ScheduledSession archived = completed.copyWith(
      sectionId: null,
      actionId: null,
    );
    expect(archived.sectionId, isNull);

    final ActionDefinition text = textDefinition();
    expect(
      ScheduledSession(
        id: 2,
        userId: 1,
        sectionId: 1,
        actionId: 2,
        definition: text,
        executedOn: sampleDate(),
        status: ScheduledActionStatus.incomplete,
      ).startTime,
      isNull,
    );

    expect(
      () => planned.copyWith(status: ScheduledActionStatus.completed),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => planned.copyWith(completionPath: ActionCompletionPath.app),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => planned.copyWith(sectionId: null),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => planned.copyWith(startTime: clock(10)),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => ScheduledSession(
        id: 3,
        userId: 1,
        sectionId: null,
        actionId: null,
        definition: text,
        executedOn: sampleDate(),
        status: ScheduledActionStatus.started,
      ),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => ScheduledSession(
        id: 4,
        userId: 1,
        sectionId: 1,
        actionId: 1,
        definition: text,
        executedOn: sampleDate(),
        startTime: clock(9),
        status: ScheduledActionStatus.incomplete,
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });
}
