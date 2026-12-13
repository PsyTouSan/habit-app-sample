import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import '../domain/support/fixtures.dart';

void main() {
  late MemoryMainTargetRepository targets;
  late MemoryScheduledSessionRepository sessions;
  late ReviewOccurrence review;
  final DateTime now = DateTime.utc(2026, 10, 16, 12);
  const Duration offset = Duration.zero;

  setUp(() {
    targets = MemoryMainTargetRepository();
    sessions = MemoryScheduledSessionRepository();
    review = ReviewOccurrence(targets, sessions);
  });

  test(
    'recording copies the current definition and uses the review path',
    () async {
      final MainTarget target = sampleMainTarget();
      await targets.save(target);
      final CalendarDate day = CalendarDate(year: 2026, month: 10, day: 16);

      await review.recordCompleted(
        mainTargetId: target.id,
        sectionId: target.sections.single.id,
        executedOn: day,
        nowUtc: now,
        utcOffset: offset,
      );

      final ScheduledSession saved = sessions.stored.single;
      expect(saved.status, ScheduledActionStatus.completed);
      expect(saved.completionPath, ActionCompletionPath.review);
      expect(saved.definition.content, '1ページ読む');
      expect(targets.stored.single.sections.single.consecutiveCount.value, 1);
      expect(
        targets.stored.single.sections.single.status,
        TargetStatus.inProgress,
      );
    },
  );

  test('recording keeps an existing definition copy', () async {
    final MainTarget target = sampleMainTarget();
    await targets.save(target);
    final ActionDefinition oldCopy = timedDefinition().copyWith(content: '昔の名前');
    final CalendarDate day = CalendarDate(year: 2026, month: 10, day: 16);
    await sessions.save(
      const SessionRules().project(
        id: 8,
        userId: 1,
        sectionId: 1,
        actionId: 1,
        definition: oldCopy,
        executedOn: day,
      ),
    );

    await review.recordCompleted(
      mainTargetId: 1,
      sectionId: 1,
      executedOn: day,
      nowUtc: now,
      utcOffset: offset,
    );

    expect(sessions.stored, hasLength(1));
    expect(sessions.stored.single.definition.content, '昔の名前');
    expect(sessions.stored.single.completionPath, ActionCompletionPath.review);
    expect(
      targets.stored.single.sections.single.action.definition.content,
      '1ページ読む',
    );
  });

  test('a future day is rejected and nothing is saved', () async {
    await targets.save(sampleMainTarget());

    expect(
      () => review.recordCompleted(
        mainTargetId: 1,
        sectionId: 1,
        executedOn: CalendarDate(year: 2026, month: 10, day: 17),
        nowUtc: now,
        utcOffset: offset,
      ),
      throwsA(
        isA<ReviewCommandException>().having(
          (ReviewCommandException error) => error.failure,
          'failure',
          ReviewCommandFailure.futureDate,
        ),
      ),
    );
    expect(sessions.stored, isEmpty);
  });

  test(
    'reaching N advances once, and undo does not restore the stage',
    () async {
      await targets.save(_goal(2));
      await review.recordCompleted(
        mainTargetId: 1,
        sectionId: 1,
        executedOn: CalendarDate(year: 2026, month: 10, day: 15),
        nowUtc: now,
        utcOffset: offset,
      );
      await review.recordCompleted(
        mainTargetId: 1,
        sectionId: 1,
        executedOn: CalendarDate(year: 2026, month: 10, day: 16),
        nowUtc: now,
        utcOffset: offset,
      );

      expect(targets.stored.single.status, TargetStatus.completed);
      expect(targets.stored.single.sections.single.goalConsecutiveCount, 2);
      expect(targets.stored.single.sections.single.consecutiveCount.value, 2);

      final ScheduledSession latest = sessions.stored.firstWhere(
        (ScheduledSession session) => session.executedOn.day == 16,
      );
      await review.undoCompleted(
        sessionId: latest.id,
        nowUtc: now,
        utcOffset: offset,
      );

      final MainTarget after = targets.stored.single;
      expect(after.status, TargetStatus.completed);
      expect(after.sections.single.status, TargetStatus.completed);
      expect(after.sections.single.goalConsecutiveCount, 2);
      expect(after.sections.single.consecutiveCount.value, 1);
      final ScheduledSession undone = sessions.stored.firstWhere(
        (ScheduledSession session) => session.id == latest.id,
      );
      expect(undone.status, ScheduledActionStatus.incomplete);
      expect(undone.completionPath, isNull);
      expect(undone.definition.content, '1ページ読む');
    },
  );

  test('undo of a future completion is rejected', () async {
    await targets.save(sampleMainTarget());
    final ScheduledSession future = const SessionRules().markCompleted(
      const SessionRules().project(
        id: 3,
        userId: 1,
        sectionId: 1,
        actionId: 1,
        definition: timedDefinition(),
        executedOn: CalendarDate(year: 2026, month: 10, day: 20),
      ),
      path: ActionCompletionPath.review,
    );
    await sessions.save(future);

    expect(
      () => review.undoCompleted(sessionId: 3, nowUtc: now, utcOffset: offset),
      throwsA(
        isA<ReviewCommandException>().having(
          (ReviewCommandException error) => error.failure,
          'failure',
          ReviewCommandFailure.futureDate,
        ),
      ),
    );
    expect(sessions.stored.single.status, ScheduledActionStatus.completed);
  });
}

MainTarget _goal(int goal) {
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
        action: sampleAction(),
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
