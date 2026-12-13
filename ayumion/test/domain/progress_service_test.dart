import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

void main() {
  const ProgressTracker progress = ProgressTracker();
  const ActionRevisionPolicy policy = ActionRevisionPolicy();
  const AchievementCalculator calculator = AchievementCalculator();
  const SessionRules sessions = SessionRules();
  const Duration tokyo = Duration(hours: 9);

  test('completion resets misses and advances when the streak reaches N', () {
    MainTarget target = _single(goal: 2, consecutive: 0, misses: 1);
    ProgressResult once = progress.recordCompletion(
      target,
      sectionId: 1,
      today: sampleDate(),
    );
    expect(once.relief, isNull);
    expect(once.mainTarget.sections.single.consecutiveCount.value, 1);
    expect(once.mainTarget.sections.single.accumulatedMissCount.value, 0);
    expect(once.mainTarget.sections.single.status, TargetStatus.inProgress);

    once = progress.recordCompletion(
      once.mainTarget,
      sectionId: 1,
      today: sampleDate(),
    );
    expect(once.mainTarget.status, TargetStatus.completed);
    expect(once.mainTarget.sections.single.status, TargetStatus.completed);
    expect(once.mainTarget.sections.single.destinationAchieved, isTrue);
    expect(
      () => progress.recordCompletion(
        once.mainTarget,
        sectionId: 1,
        today: sampleDate(),
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('opening the next section leaves earlier achievements in place', () {
    final MainTarget target = MainTarget(
      id: 1,
      userId: 1,
      vision: '本を読み終える',
      subTargets: <SubTarget>[SubTarget(id: 10, goalConsecutiveCount: 1)],
      sections: <Section>[
        Section.towardSubTarget(
          id: 1,
          stage: Stage(value: 1),
          destinationSubTargetId: 10,
          action: sampleAction(id: 1),
          status: TargetStatus.inProgress,
        ),
        Section.towardMainTarget(
          id: 2,
          stage: Stage(value: 2),
          action: sampleAction(id: 2),
          status: TargetStatus.incomplete,
        ),
      ],
      status: TargetStatus.inProgress,
    );
    final ProgressResult done = progress.recordCompletion(
      target,
      sectionId: 1,
      today: sampleDate(),
    );
    expect(done.mainTarget.sections[0].status, TargetStatus.completed);
    expect(done.mainTarget.sections[1].status, TargetStatus.inProgress);
    expect(done.mainTarget.sections[1].consecutiveCount.value, 0);
    expect(done.mainTarget.status, TargetStatus.inProgress);
  });

  test(
    'misses within the allowance keep the streak, then one section is relieved',
    () {
      final MainTarget target = _single(goal: 4, consecutive: 3);
      final ProgressResult tolerated = progress.recordOverdue(
        target,
        sectionId: 1,
        today: sampleDate(),
      );
      expect(tolerated.relief, isNull);
      expect(tolerated.mainTarget.sections.single.consecutiveCount.value, 3);
      expect(
        tolerated.mainTarget.sections.single.accumulatedMissCount.value,
        1,
      );

      final ProgressResult relieved = progress.recordOverdue(
        tolerated.mainTarget,
        sectionId: 1,
        today: sampleDate(),
      );
      expect(
        relieved.relief,
        ReliefResult.lowerGoal(nextGoalConsecutiveCount: 2),
      );
      expect(relieved.mainTarget.sections.single.goalConsecutiveCount, 4);
      expect(relieved.mainTarget.sections.single.consecutiveCount.value, 2);
      expect(relieved.mainTarget.sections.single.accumulatedMissCount.value, 1);
      expect(relieved.mainTarget.sections.single.lowestStageReliefCount, 1);
      expect(
        relieved.mainTarget.sections.single.action.definition,
        target.sections.single.action.definition,
      );
    },
  );

  test('lowering the stage keeps achieved N and restarts that section', () {
    final MainTarget target = _twoStages(secondGoal: 1, allowedMisses: 0);
    final ActionDefinition kept = target.sections[0].action.definition;
    final ProgressResult relieved = progress.recordOverdue(
      target,
      sectionId: 2,
      today: sampleDate(),
    );
    expect(
      relieved.relief,
      ReliefResult.lowerStage(nextStage: Stage(value: 1)),
    );

    final Section reopened = relieved.mainTarget.sections[0];
    final Section failed = relieved.mainTarget.sections[1];
    expect(reopened.status, TargetStatus.inProgress);
    expect(reopened.destinationAchieved, isTrue);
    expect(reopened.consecutiveCount.value, 7);
    expect(reopened.action.definition, kept);
    expect(failed.status, TargetStatus.incomplete);
    expect(failed.consecutiveCount.value, 0);
    expect(failed.destinationAchieved, isFalse);
    expect(reopened.lowestStageReliefCount, 0);

    final AchievementRatio ratio = calculator.ratioOf(relieved.mainTarget);
    expect(ratio.numerator, 7);
    expect(ratio.denominator, 8);
    expect(calculator.currentStateOf(relieved.mainTarget).stage.value, 1);
    expect(relieved.mainTarget.status, TargetStatus.inProgress);
  });

  test('the second relief on the lowest stage only suggests a lower hurdle', () {
    final MainTarget quiet = _single(goal: 1, allowedMisses: 0);
    final ProgressResult first = progress.recordOverdue(
      quiet,
      sectionId: 1,
      today: sampleDate(),
    );
    expect(first.relief, ReliefResult.continueSameAction());
    expect(first.mainTarget.sections.single.lowestStageReliefCount, 1);
    expect(
      first.mainTarget.sections.single.action.definition,
      quiet.sections.single.action.definition,
    );

    final MainTarget ready = _single(goal: 1, allowedMisses: 0, reliefCount: 1);
    final ProgressResult second = progress.recordOverdue(
      ready,
      sectionId: 1,
      today: sampleDate(),
    );
    expect(
      second.relief,
      ReliefResult.continueSameAction(suggestLowerHurdle: true),
    );
    expect(second.mainTarget.sections.single.lowestStageReliefCount, 2);
    expect(second.mainTarget.sections.single.goalConsecutiveCount, 1);
    expect(
      second.mainTarget.sections.single.action.definition.content,
      ready.sections.single.action.definition.content,
    );
  });

  test('zero allowance relieves on the first overdue of that section only', () {
    final MainTarget target = _twoStages(secondGoal: 3, allowedMisses: 0);
    final ProgressResult relieved = progress.recordOverdue(
      target,
      sectionId: 2,
      today: sampleDate(),
    );
    expect(relieved.relief?.kind, ReliefKind.lowerStage);
    expect(relieved.mainTarget.subTargets.single.goalConsecutiveCount, 7);
    expect(
      goalConsecutiveCountOf(
        relieved.mainTarget,
        relieved.mainTarget.sections[1],
      ),
      3,
    );
    expect(relieved.mainTarget.sections[0].status, TargetStatus.inProgress);
    expect(relieved.mainTarget.sections[0].consecutiveCount.value, 7);
    expect(relieved.mainTarget.sections[1].status, TargetStatus.incomplete);
  });

  test('recount uses remaining sessions and does not restore N or stage', () {
    final MainTarget target = _single(goal: 4, consecutive: 3);
    final ScheduledSession first = sessions.markCompleted(
      _planned(1, CalendarDate(year: 2026, month: 10, day: 13)),
      path: ActionCompletionPath.app,
    );
    final ScheduledSession missed = _planned(
      2,
      CalendarDate(year: 2026, month: 10, day: 14),
    );
    final ScheduledSession third = sessions.markCompleted(
      _planned(3, CalendarDate(year: 2026, month: 10, day: 15)),
      path: ActionCompletionPath.review,
    );

    final MainTarget recounted = progress.recountStreak(
      target,
      sectionId: 1,
      sessions: <ScheduledSession>[third, first, missed],
      overdueSessionIds: <int>{2},
    );
    expect(recounted.sections.single.consecutiveCount.value, 2);
    expect(recounted.sections.single.accumulatedMissCount.value, 0);
    expect(recounted.sections.single.goalConsecutiveCount, 4);

    final ScheduledSession undone = sessions.markIncomplete(first);
    expect(undone.completionPath, isNull);
    expect(undone.definition, first.definition);
    expect(undone.status, ScheduledActionStatus.incomplete);

    final MainTarget redrawn = progress.recountStreak(
      recounted,
      sectionId: 1,
      sessions: <ScheduledSession>[undone, missed, third],
      overdueSessionIds: <int>{1, 2},
    );
    expect(redrawn.sections.single.consecutiveCount.value, 1);
    expect(redrawn.sections.single.goalConsecutiveCount, 4);
    expect(redrawn.sections.single.stage.value, 1);
  });

  test(
    'review closes the section once when the recounted streak reaches N',
    () {
      final List<ScheduledSession> done = <ScheduledSession>[
        sessions.markCompleted(
          _planned(1, CalendarDate(year: 2026, month: 10, day: 13)),
          path: ActionCompletionPath.review,
        ),
        sessions.markCompleted(
          _planned(2, CalendarDate(year: 2026, month: 10, day: 14)),
          path: ActionCompletionPath.review,
        ),
      ];
      final MainTarget closed = progress.recountAndCloseGoal(
        _single(goal: 2, consecutive: 9),
        sectionId: 1,
        sessions: done,
        overdueSessionIds: const <int>{},
        today: sampleDate(),
      );
      expect(closed.status, TargetStatus.completed);
      expect(closed.sections.single.status, TargetStatus.completed);
      expect(closed.sections.single.goalConsecutiveCount, 2);
      expect(closed.sections.single.consecutiveCount.value, 2);

      final MainTarget again = progress.recountAndCloseGoal(
        closed,
        sectionId: 1,
        sessions: <ScheduledSession>[
          ...done,
          sessions.markCompleted(
            _planned(3, CalendarDate(year: 2026, month: 10, day: 15)),
            path: ActionCompletionPath.review,
          ),
        ],
        overdueSessionIds: const <int>{},
        today: sampleDate(),
      );
      expect(again.sections, hasLength(1));
      expect(again.sections.single.status, TargetStatus.completed);
      expect(again.sections.single.goalConsecutiveCount, 2);
    },
  );

  test('review below N keeps the section in progress', () {
    final MainTarget kept = progress.recountAndCloseGoal(
      _single(goal: 4),
      sectionId: 1,
      sessions: <ScheduledSession>[
        sessions.markCompleted(
          _planned(1, CalendarDate(year: 2026, month: 10, day: 13)),
          path: ActionCompletionPath.review,
        ),
      ],
      overdueSessionIds: const <int>{},
      today: sampleDate(),
    );
    expect(kept.sections.single.status, TargetStatus.inProgress);
    expect(kept.sections.single.consecutiveCount.value, 1);
    expect(kept.sections.single.goalConsecutiveCount, 4);
  });

  test('recording a finished section does not open the next stage', () {
    final MainTarget target = _twoStages(secondGoal: 3);
    final ScheduledSession extra = sessions.markCompleted(
      const SessionRules().project(
        id: 4,
        userId: 1,
        sectionId: 1,
        actionId: 1,
        definition: timedDefinition(),
        executedOn: CalendarDate(year: 2026, month: 10, day: 12),
      ),
      path: ActionCompletionPath.review,
    );
    final MainTarget next = progress.recountAndCloseGoal(
      target,
      sectionId: 1,
      sessions: <ScheduledSession>[extra],
      overdueSessionIds: const <int>{},
      today: sampleDate(),
    );
    expect(next.sections[0].status, TargetStatus.completed);
    expect(next.sections[1].status, TargetStatus.inProgress);
    expect(next.sections[1].goalConsecutiveCount, 3);
    expect(next.subTargets.single.goalConsecutiveCount, 7);
  });

  test('replacing a definition leaves copied session results alone', () {
    final ReminderNotification reminder = ReminderNotification(
      id: 5,
      actionId: 1,
      title: '読む',
      body: '段1、連続0、達成0/0',
      notifyAt: DateTime.utc(2026, 10, 15, 0),
    );
    final MainTarget target = _single(
      goal: 7,
      definition: timedDefinition(
        notificationEnabled: true,
        remindLeadTime: RemindLeadTime(),
      ),
      reminder: reminder,
    );
    final ScheduledSession planned = sessions.project(
      id: 8,
      userId: 1,
      sectionId: 1,
      actionId: 1,
      definition: target.sections.single.action.definition,
      executedOn: sampleDate(),
    );
    final ActionDefinition next = textDefinition();
    final MainTarget replaced = policy
        .revise(
          target,
          actionId: 1,
          revision: ActionRevision(definition: next, goalConsecutiveCount: 7),
          today: sampleDate(),
        )
        .mainTarget;
    expect(replaced.sections.single.action.definition, next);
    expect(replaced.sections.single.action.reminder, isNull);
    expect(replaced.sections.single.action.startOn, sampleDate());
    expect(planned.definition.timeRange, isNotNull);
    expect(planned.status, ScheduledActionStatus.incomplete);

    final MainTarget withGoal = policy
        .revise(
          target,
          actionId: 1,
          revision: ActionRevision(definition: next, goalConsecutiveCount: 4),
          today: sampleDate(),
        )
        .mainTarget;
    expect(withGoal.sections.single.goalConsecutiveCount, 4);
    expect(planned.definition.content, '1ページ読む');
  });

  test('replacing a start date leaves the other action alone', () {
    final CalendarDate later = CalendarDate(year: 2026, month: 11, day: 1);
    final SubTarget sub = SubTarget(
      id: 10,
      vision: '章',
      goalConsecutiveCount: 7,
    );
    final MainTarget target = MainTarget(
      id: 1,
      userId: 1,
      vision: '毎日読む',
      subTargets: <SubTarget>[sub],
      sections: <Section>[
        Section.towardSubTarget(
          id: 11,
          stage: Stage(value: 1),
          destinationSubTargetId: sub.id,
          action: sampleAction(id: 11),
          status: TargetStatus.inProgress,
        ),
        Section.towardMainTarget(
          id: 12,
          stage: Stage(value: 2),
          action: sampleAction(id: 12).copyWith(startOn: later),
          status: TargetStatus.incomplete,
        ),
      ],
      status: TargetStatus.inProgress,
    );
    final CalendarDate moved = CalendarDate(year: 2026, month: 10, day: 20);
    final MainTarget replaced = policy
        .revise(
          target,
          actionId: 11,
          revision: ActionRevision(
            definition: textDefinition(),
            goalConsecutiveCount: 7,
            startOn: moved,
          ),
          today: CalendarDate(year: 2026, month: 10, day: 14),
        )
        .mainTarget;
    expect(replaced.sections.first.action.startOn, moved);
    expect(replaced.sections.first.action.anchorOn, moved);
    expect(replaced.sections.last.action.startOn, later);
  });

  test('opening the next stage late moves only its schedule anchor', () {
    final CalendarDate late = CalendarDate(year: 2026, month: 10, day: 25);
    final MainTarget target = _twoStages(secondGoal: 3).copyWith(
      sections: <Section>[
        _twoStages(secondGoal: 3).sections.first.copyWith(
          status: TargetStatus.inProgress,
          consecutiveCount: ConsecutiveCount(value: 6),
        ),
        _twoStages(
          secondGoal: 3,
        ).sections.last.copyWith(status: TargetStatus.incomplete),
      ],
    );
    final MainTarget opened = progress
        .recordCompletion(target, sectionId: 1, today: late)
        .mainTarget;
    final Section second = opened.sections.last;
    expect(second.status, TargetStatus.inProgress);
    expect(second.action.startOn, sampleDate());
    expect(second.action.anchorOn, late);

    final MainTarget early = progress
        .recordCompletion(
          target,
          sectionId: 1,
          today: CalendarDate(year: 2026, month: 10, day: 1),
        )
        .mainTarget;
    expect(early.sections.last.action.scheduleAnchorOn, isNull);
  });

  group('revising an action mid-way', () {
    final CalendarDate today = CalendarDate(year: 2026, month: 10, day: 22);

    test('N below the streak is rejected', () {
      final MainTarget target = _single(goal: 5, consecutive: 3);
      expect(
        () => policy.revise(
          target,
          actionId: 1,
          revision: ActionRevision(
            definition: timedDefinition(),
            goalConsecutiveCount: 2,
          ),
          today: today,
        ),
        throwsA(isA<DomainInvariantException>()),
      );
      expect(policy.minimumGoalOf(target.sections.single, today: today), 3);
    });

    test('N equal to the streak asks first, then closes and opens next', () {
      final MainTarget target = _threeStages(firstStreak: 3, firstGoal: 5);
      final ActionRevisionOutcome asked = policy.revise(
        target,
        actionId: 11,
        revision: ActionRevision(
          definition: timedDefinition(),
          goalConsecutiveCount: 3,
        ),
        today: today,
      );
      expect(asked.goalConfirmationRequired, isTrue);
      expect(asked.mainTarget, target);

      final MainTarget closed = policy
          .revise(
            target,
            actionId: 11,
            revision: ActionRevision(
              definition: timedDefinition(),
              goalConsecutiveCount: 3,
              confirmGoalReached: true,
            ),
            today: today,
          )
          .mainTarget;
      expect(closed.sections[0].status, TargetStatus.completed);
      expect(closed.subTargets.first.goalConsecutiveCount, 3);
      expect(closed.sections[1].status, TargetStatus.inProgress);
      expect(closed.sections[1].action.startOn, _secondStart);
      expect(closed.status, TargetStatus.inProgress);
    });

    test('a completed section rejects start date, interval and N', () {
      final MainTarget target = _twoStages(secondGoal: 3);
      final ActionDefinition kept = target.sections.first.action.definition;
      ActionRevisionOutcome revise({
        ActionDefinition? definition,
        int goal = 7,
        CalendarDate? startOn,
      }) {
        return policy.revise(
          target,
          actionId: 1,
          revision: ActionRevision(
            definition: definition ?? kept,
            goalConsecutiveCount: goal,
            startOn: startOn,
          ),
          today: today,
        );
      }

      expect(
        () => revise(startOn: today),
        throwsA(isA<DomainInvariantException>()),
      );
      expect(
        () => revise(
          definition: kept.copyWith(interval: ActionInterval(days: 2)),
        ),
        throwsA(isA<DomainInvariantException>()),
      );
      expect(() => revise(goal: 6), throwsA(isA<DomainInvariantException>()));
      expect(
        policy.phaseOf(target.sections.first, today: today),
        RevisionPhase.closed,
      );
    });

    test('a waiting section shifts later ones only when asked', () {
      final MainTarget target = _threeStages();
      final CalendarDate moved = CalendarDate(year: 2026, month: 11, day: 3);
      final ActionRevision onlyMove = ActionRevision(
        definition: timedDefinition(),
        goalConsecutiveCount: 7,
        startOn: moved,
      );
      final MainTarget kept = policy
          .revise(target, actionId: 12, revision: onlyMove, today: today)
          .mainTarget;
      expect(kept.sections[1].action.startOn, moved);
      expect(kept.sections[2].action.startOn, _thirdStart);
      expect(
        policy.followingShiftDays(
          target,
          actionId: 12,
          revision: onlyMove,
          today: today,
        ),
        2,
      );

      final MainTarget shifted = policy
          .revise(
            target,
            actionId: 12,
            revision: ActionRevision(
              definition: timedDefinition(),
              goalConsecutiveCount: 7,
              startOn: moved,
              shiftFollowing: true,
            ),
            today: today,
          )
          .mainTarget;
      expect(
        shifted.sections[2].action.startOn,
        CalendarDate(year: 2026, month: 11, day: 10),
      );

      final MainTarget longer = policy
          .revise(
            target,
            actionId: 12,
            revision: ActionRevision(
              definition: timedDefinition().copyWith(
                interval: ActionInterval(days: 2),
              ),
              goalConsecutiveCount: 7,
              shiftFollowing: true,
            ),
            today: today,
          )
          .mainTarget;
      expect(longer.subTargets[1].goalConsecutiveCount, 7);
      expect(
        longer.sections[2].action.startOn,
        CalendarDate(year: 2026, month: 11, day: 15),
      );
      expect(
        policy.followingShiftDays(
          target,
          actionId: 13,
          revision: onlyMove,
          today: today,
        ),
        isNull,
      );
    });

    test('a waiting section cannot move into the past', () {
      expect(
        () => policy.revise(
          _threeStages(),
          actionId: 12,
          revision: ActionRevision(
            definition: timedDefinition(),
            goalConsecutiveCount: 7,
            startOn: CalendarDate(year: 2026, month: 10, day: 21),
          ),
          today: today,
        ),
        throwsA(isA<DomainInvariantException>()),
      );
    });

    test('a running interval change freezes past dates and keeps streak', () {
      final ActionDefinition everyThird = timedDefinition().copyWith(
        interval: ActionInterval(days: 3),
      );
      final MainTarget target = _single(
        goal: 7,
        consecutive: 2,
        definition: everyThird,
      );
      final ActionRevisionOutcome daily = policy.revise(
        target,
        actionId: 1,
        revision: ActionRevision(
          definition: timedDefinition(),
          goalConsecutiveCount: 7,
        ),
        today: today,
      );
      final Section section = daily.mainTarget.sections.single;
      expect(daily.frozenDates, <CalendarDate>[
        CalendarDate(year: 2026, month: 10, day: 15),
        CalendarDate(year: 2026, month: 10, day: 18),
        CalendarDate(year: 2026, month: 10, day: 21),
      ]);
      expect(daily.previousDefinition, everyThird);
      expect(section.action.startOn, sampleDate());
      expect(
        section.action.anchorOn,
        CalendarDate(year: 2026, month: 10, day: 23),
      );
      expect(section.consecutiveCount.value, 2);
      expect(section.overdueFoldedThrough, today);

      final CalendarDate resume = CalendarDate(year: 2026, month: 10, day: 30);
      final ActionRevisionOutcome paused = policy.revise(
        target,
        actionId: 1,
        revision: ActionRevision(
          definition: everyThird,
          goalConsecutiveCount: 7,
          startOn: resume,
        ),
        today: today,
      );
      final Section pausedSection = paused.mainTarget.sections.single;
      expect(paused.frozenDates, hasLength(3));
      expect(pausedSection.action.startOn, sampleDate());
      expect(pausedSection.action.anchorOn, resume);
      expect(pausedSection.consecutiveCount.value, 2);
      expect(
        pausedSection.overdueFoldedThrough,
        CalendarDate(year: 2026, month: 10, day: 29),
      );
      expect(
        () => policy.revise(
          target,
          actionId: 1,
          revision: ActionRevision(
            definition: everyThird,
            goalConsecutiveCount: 7,
            startOn: CalendarDate(year: 2026, month: 10, day: 21),
          ),
          today: today,
        ),
        throwsA(isA<DomainInvariantException>()),
      );
    });
  });

  test('a started session is not an overdue miss until the deadline', () {
    final ScheduledSession planned = sessions.project(
      id: 1,
      userId: 1,
      sectionId: 1,
      actionId: 1,
      definition: timedDefinition(),
      executedOn: sampleDate(),
    );
    final ScheduledSession started = sessions.markStarted(planned);
    final DateTime during = DateTime.utc(2026, 10, 15, 0, 30);
    final DateTime afterDeadline = DateTime.utc(2026, 10, 15, 15, 30);
    expect(started.status, ScheduledActionStatus.started);
    expect(
      sessions.countsAsOverdueMiss(
        session: started,
        nowUtc: during,
        utcOffset: tokyo,
      ),
      isFalse,
    );
    expect(
      sessions.countsAsOverdueMiss(
        session: started,
        nowUtc: afterDeadline,
        utcOffset: tokyo,
      ),
      isTrue,
    );
    expect(
      sessions.countsAsOverdueMiss(
        session: sessions.markCompleted(
          started,
          path: ActionCompletionPath.notification,
        ),
        nowUtc: afterDeadline,
        utcOffset: tokyo,
      ),
      isFalse,
    );
    expect(
      () => sessions.markStarted(
        sessions.markCompleted(planned, path: ActionCompletionPath.app),
      ),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('cross-midnight sessions belong to the start day', () {
    final ActionDefinition overnight = timedDefinition(
      start: clock(23, 30),
      end: clock(0, 30),
    );
    final ScheduledSession planned = sessions.project(
      id: 1,
      userId: 1,
      sectionId: 1,
      actionId: 1,
      definition: overnight,
      executedOn: sampleDate(),
    );
    expect(planned.executedOn, sampleDate());
    expect(planned.startTime, clock(23, 30));
    expect(planned.completionTime, clock(0, 30));
  });
}

MainTarget _single({
  required int goal,
  int consecutive = 0,
  int misses = 0,
  int allowedMisses = 1,
  int reliefCount = 0,
  ActionDefinition? definition,
  ReminderNotification? reminder,
}) {
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '毎日読む',
    subTargets: const <SubTarget>[],
    sections: <Section>[
      Section.towardMainTarget(
        id: 1,
        stage: Stage(value: 1),
        goalConsecutiveCount: goal,
        action: sampleAction(definition: definition, reminder: reminder),
        consecutiveCount: ConsecutiveCount(value: consecutive),
        accumulatedMissCount: AccumulatedMissCount(value: misses),
        allowedMissCount: AllowedMissCount(value: allowedMisses),
        lowestStageReliefCount: reliefCount,
        status: TargetStatus.inProgress,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

MainTarget _twoStages({required int secondGoal, int allowedMisses = 1}) {
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '本を読み終える',
    subTargets: <SubTarget>[SubTarget(id: 10, goalConsecutiveCount: 7)],
    sections: <Section>[
      Section.towardSubTarget(
        id: 1,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        action: sampleAction(id: 1),
        consecutiveCount: ConsecutiveCount(value: 7),
        status: TargetStatus.completed,
      ),
      Section.towardMainTarget(
        id: 2,
        stage: Stage(value: 2),
        goalConsecutiveCount: secondGoal,
        action: sampleAction(id: 2),
        allowedMissCount: AllowedMissCount(value: allowedMisses),
        status: TargetStatus.inProgress,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

final CalendarDate _secondStart = CalendarDate(year: 2026, month: 11, day: 1);
final CalendarDate _thirdStart = CalendarDate(year: 2026, month: 11, day: 8);

MainTarget _threeStages({int firstStreak = 0, int firstGoal = 7}) {
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '本を読み終える',
    subTargets: <SubTarget>[
      SubTarget(id: 10, goalConsecutiveCount: firstGoal),
      SubTarget(id: 20, goalConsecutiveCount: 7),
    ],
    sections: <Section>[
      Section.towardSubTarget(
        id: 11,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        action: sampleAction(id: 11),
        consecutiveCount: ConsecutiveCount(value: firstStreak),
        status: TargetStatus.inProgress,
      ),
      Section.towardSubTarget(
        id: 12,
        stage: Stage(value: 2),
        destinationSubTargetId: 20,
        action: sampleAction(id: 12).copyWith(startOn: _secondStart),
        status: TargetStatus.incomplete,
      ),
      Section.towardMainTarget(
        id: 13,
        stage: Stage(value: 3),
        action: sampleAction(id: 13).copyWith(startOn: _thirdStart),
        status: TargetStatus.incomplete,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

ScheduledSession _planned(int id, CalendarDate date) {
  return const SessionRules().project(
    id: id,
    userId: 1,
    sectionId: 1,
    actionId: 1,
    definition: timedDefinition(),
    executedOn: date,
  );
}
