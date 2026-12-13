import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import '../domain/support/fixtures.dart';

void main() {
  late MemoryMainTargetRepository targets;
  late MemoryScheduledSessionRepository sessions;
  late ApplyDueRelief relief;
  const Duration offset = Duration.zero;
  final DateTime oneDayLater = DateTime.utc(2026, 10, 17, 12);
  final DateTime twoDaysLater = DateTime.utc(2026, 10, 18, 12);
  final CalendarDate start = CalendarDate(year: 2026, month: 10, day: 16);

  setUp(() {
    targets = MemoryMainTargetRepository();
    sessions = MemoryScheduledSessionRepository();
    relief = ApplyDueRelief(targets, sessions);
  });

  test('one miss inside the allowance keeps the streak', () async {
    final ActionDefinition definition = timedDefinition();
    await targets.save(
      _single(start: start, definition: definition, goal: 4, consecutive: 3),
    );

    final DueReliefResult once = await relief.apply(
      userId: 1,
      nowUtc: oneDayLater,
      utcOffset: offset,
    );

    final Section section = once.targets.single.sections.single;
    expect(section.consecutiveCount.value, 3);
    expect(section.accumulatedMissCount.value, 1);
    expect(section.goalConsecutiveCount, 4);
    expect(once.prompts, isEmpty);
    expect(section.action.definition, definition);
    expect(sessions.stored, hasLength(1));
    expect(sessions.stored.single.status, ScheduledActionStatus.incomplete);

    final DueReliefResult again = await relief.apply(
      userId: 1,
      nowUtc: oneDayLater,
      utcOffset: offset,
    );
    expect(again.prompts, isEmpty);
    expect(again.targets.single.sections.single.accumulatedMissCount.value, 1);
    expect(sessions.stored, hasLength(1));
  });

  test('the miss after the allowance lowers N once', () async {
    final ActionDefinition definition = timedDefinition();
    await targets.save(
      _single(start: start, definition: definition, goal: 4, consecutive: 3),
    );

    final DueReliefResult applied = await relief.apply(
      userId: 1,
      nowUtc: twoDaysLater,
      utcOffset: offset,
    );
    final Section section = applied.targets.single.sections.single;
    expect(section.goalConsecutiveCount, 4);
    expect(section.consecutiveCount.value, 2);
    expect(section.accumulatedMissCount.value, 1);
    expect(applied.prompts, isEmpty);
    expect(section.action.definition, definition);

    final DueReliefResult again = await relief.apply(
      userId: 1,
      nowUtc: twoDaysLater,
      utcOffset: offset,
    );
    expect(again.targets.single.sections.single.goalConsecutiveCount, 4);
    expect(again.targets.single.sections.single.consecutiveCount.value, 2);
    expect(again.prompts, isEmpty);
    expect(sessions.stored, hasLength(2));
  });

  test(
    'the second lowest-stage relief suggests without changing the definition',
    () async {
      final ActionDefinition definition = timedDefinition();
      await targets.save(
        _single(
          start: start,
          definition: definition,
          goal: 1,
          allowedMisses: 0,
          reliefCount: 1,
        ),
      );

      final DueReliefResult applied = await relief.apply(
        userId: 1,
        nowUtc: oneDayLater,
        utcOffset: offset,
      );
      final Section section = applied.targets.single.sections.single;
      expect(section.lowestStageReliefCount, 2);
      expect(section.goalConsecutiveCount, 1);
      expect(section.action.definition, definition);
      expect(applied.prompts, hasLength(1));
      expect(applied.prompts.single.sectionId, section.id);
      expect(applied.prompts.single.adjustments, isNotEmpty);

      final DueReliefResult again = await relief.apply(
        userId: 1,
        nowUtc: oneDayLater,
        utcOffset: offset,
      );
      expect(again.prompts, isEmpty);
      expect(again.targets.single.sections.single.lowestStageReliefCount, 2);
      expect(
        again.targets.single.sections.single.action.definition,
        definition,
      );
    },
  );

  test('lowering the stage keeps an achieved destination', () async {
    await targets.save(_twoStages(start: start));

    final DueReliefResult applied = await relief.apply(
      userId: 1,
      nowUtc: oneDayLater,
      utcOffset: offset,
    );
    final List<Section> sections = applied.targets.single.sections;
    expect(sections.first.status, TargetStatus.inProgress);
    expect(sections.first.destinationAchieved, isTrue);
    expect(sections.first.consecutiveCount.value, 7);
    expect(sections.last.status, TargetStatus.incomplete);
    expect(applied.prompts, isEmpty);

    final DueReliefResult again = await relief.apply(
      userId: 1,
      nowUtc: oneDayLater,
      utcOffset: offset,
    );
    expect(again.targets.single.sections.first.status, TargetStatus.inProgress);
    expect(again.targets.single.sections.last.status, TargetStatus.incomplete);
    expect(again.targets.single.sections.first.destinationAchieved, isTrue);
  });

  test('a stage opened late does not count days before it opened', () async {
    final CalendarDate opened = CalendarDate(year: 2026, month: 10, day: 20);
    final MainTarget late = _lateSecondStage(
      firstStart: CalendarDate(year: 2026, month: 10, day: 10),
      secondStart: start,
    );
    final ProgressResult advanced = const ProgressTracker().recordCompletion(
      late,
      sectionId: 1,
      today: opened,
    );
    await targets.save(advanced.mainTarget);

    final DueReliefResult applied = await relief.apply(
      userId: 1,
      nowUtc: DateTime.utc(2026, 10, 20, 12),
      utcOffset: offset,
    );
    final Section second = applied.targets.single.sections.last;
    expect(second.status, TargetStatus.inProgress);
    expect(second.accumulatedMissCount.value, 0);
    expect(second.goalConsecutiveCount, 3);
    expect(second.action.startOn, start);
    expect(second.action.anchorOn, opened);
    expect(sessions.stored, isEmpty);
  });

  test(
    'changing every 3 days to daily does not count the skipped days',
    () async {
      final CalendarDate opened = CalendarDate(year: 2026, month: 10, day: 10);
      final ActionDefinition everyThird = timedDefinition().copyWith(
        interval: ActionInterval(days: 3),
      );
      await targets.save(
        _single(
          start: opened,
          definition: everyThird,
          goal: 10,
          consecutive: 3,
        ),
      );
      await _completeOn(sessions, everyThird, <int>[10, 13, 16]);

      await ReviseAction(targets, sessions).execute(
        mainTargetId: 1,
        actionId: 1,
        definition: everyThird.copyWith(interval: ActionInterval(days: 1)),
        nowUtc: DateTime.utc(2026, 10, 17, 12),
        utcOffset: offset,
      );
      final DueReliefResult applied = await relief.apply(
        userId: 1,
        nowUtc: DateTime.utc(2026, 10, 18, 12),
        utcOffset: offset,
      );

      final Section section = applied.targets.single.sections.single;
      expect(
        section.action.anchorOn,
        CalendarDate(year: 2026, month: 10, day: 18),
      );
      expect(section.accumulatedMissCount.value, 0);
      expect(section.consecutiveCount.value, 3);
      expect(section.goalConsecutiveCount, 10);
    },
  );

  test('postponing a running action keeps the streak', () async {
    final ActionDefinition daily = timedDefinition();
    await targets.save(
      _single(
        start: CalendarDate(year: 2026, month: 10, day: 14),
        definition: daily,
        goal: 10,
        consecutive: 3,
      ),
    );
    await _completeOn(sessions, daily, <int>[14, 15, 16]);

    await ReviseAction(targets, sessions).execute(
      mainTargetId: 1,
      actionId: 1,
      startOn: CalendarDate(year: 2026, month: 10, day: 20),
      nowUtc: DateTime.utc(2026, 10, 17, 8),
      utcOffset: offset,
    );
    final DueReliefResult applied = await relief.apply(
      userId: 1,
      nowUtc: DateTime.utc(2026, 10, 20, 12),
      utcOffset: offset,
    );

    final Section section = applied.targets.single.sections.single;
    expect(section.accumulatedMissCount.value, 0);
    expect(section.consecutiveCount.value, 3);
    expect(section.goalConsecutiveCount, 10);
  });
}

/// 2026年10月の [days] に、完了した記録を残す。
Future<void> _completeOn(
  MemoryScheduledSessionRepository sessions,
  ActionDefinition definition,
  List<int> days,
) async {
  const SessionRules rules = SessionRules();
  for (final int day in days) {
    await sessions.save(
      rules.markCompleted(
        rules.project(
          id: day,
          userId: 1,
          sectionId: 1,
          actionId: 1,
          definition: definition,
          executedOn: CalendarDate(year: 2026, month: 10, day: day),
        ),
        path: ActionCompletionPath.app,
      ),
    );
  }
}

MainTarget _lateSecondStage({
  required CalendarDate firstStart,
  required CalendarDate secondStart,
}) {
  return MainTarget(
    id: 1,
    userId: 1,
    vision: '本を読み終える',
    subTargets: <SubTarget>[SubTarget(id: 10, goalConsecutiveCount: 1)],
    sections: <Section>[
      Section.towardSubTarget(
        id: 1,
        stage: Stage(value: 1),
        destinationSubTargetId: 10,
        action: sampleAction(id: 1).copyWith(startOn: firstStart),
        status: TargetStatus.inProgress,
      ),
      Section.towardMainTarget(
        id: 2,
        stage: Stage(value: 2),
        goalConsecutiveCount: 3,
        action: sampleAction(id: 2).copyWith(startOn: secondStart),
        status: TargetStatus.incomplete,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

MainTarget _single({
  required CalendarDate start,
  required ActionDefinition definition,
  required int goal,
  int consecutive = 0,
  int allowedMisses = 1,
  int reliefCount = 0,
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
        action: sampleAction(definition: definition).copyWith(startOn: start),
        consecutiveCount: ConsecutiveCount(value: consecutive),
        allowedMissCount: AllowedMissCount(value: allowedMisses),
        lowestStageReliefCount: reliefCount,
        status: TargetStatus.inProgress,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

MainTarget _twoStages({required CalendarDate start}) {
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
        action: sampleAction(id: 1).copyWith(startOn: start),
        consecutiveCount: ConsecutiveCount(value: 7),
        status: TargetStatus.completed,
      ),
      Section.towardMainTarget(
        id: 2,
        stage: Stage(value: 2),
        goalConsecutiveCount: 1,
        action: sampleAction(id: 2).copyWith(startOn: start),
        allowedMissCount: AllowedMissCount(value: 0),
        status: TargetStatus.inProgress,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

final class MemoryMainTargetRepository implements MainTargetRepository {
  final List<MainTarget> stored = <MainTarget>[];

  @override
  Future<void> delete(int id) async {
    stored.removeWhere((MainTarget target) => target.id == id);
  }

  @override
  Future<MainTarget?> findById(int id) async {
    for (final MainTarget target in stored) {
      if (target.id == id) {
        return target;
      }
    }
    return null;
  }

  @override
  Future<List<MainTarget>> findByUserId(int userId) async {
    return stored
        .where((MainTarget target) => target.userId == userId)
        .toList();
  }

  @override
  Future<void> save(MainTarget target) async {
    stored.removeWhere((MainTarget item) => item.id == target.id);
    stored.add(target);
  }
}

final class MemoryScheduledSessionRepository
    implements ScheduledSessionRepository {
  final List<ScheduledSession> stored = <ScheduledSession>[];

  @override
  Future<ScheduledSession?> findById(int id) async {
    for (final ScheduledSession session in stored) {
      if (session.id == id) {
        return session;
      }
    }
    return null;
  }

  @override
  Future<List<ScheduledSession>> findByUserId(int userId) async {
    return stored
        .where((ScheduledSession session) => session.userId == userId)
        .toList();
  }

  @override
  Future<void> releaseLinks({
    required Iterable<int> sectionIds,
    required Iterable<int> actionIds,
  }) async {}

  @override
  Future<void> save(ScheduledSession session) async {
    stored.removeWhere((ScheduledSession item) => item.id == session.id);
    stored.add(session);
  }
}
