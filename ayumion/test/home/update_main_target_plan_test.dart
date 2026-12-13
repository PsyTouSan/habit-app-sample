import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import '../domain/support/fixtures.dart';

void main() {
  late _MemoryTargets targets;
  late _MemorySessions sessions;
  late UpdateMainTargetPlan update;
  late DeleteMainTarget remove;
  final CalendarDate later = CalendarDate(year: 2026, month: 12, day: 1);
  final DateTime notifyAt = DateTime.utc(2026, 10, 15, 8, 30);
  final DateTime beforeStart = DateTime.utc(2026, 10, 1, 12);

  setUp(() {
    targets = _MemoryTargets();
    sessions = _MemorySessions();
    update = UpdateMainTargetPlan(targets, sessions);
    remove = DeleteMainTarget(targets);
  });

  test('updates the vision and stage 1 start date only', () async {
    final ReminderNotification reminder = ReminderNotification(
      id: 11,
      actionId: 11,
      title: '読む',
      body: '本文',
      notifyAt: notifyAt,
    );
    final MainTarget original = _ladder(reminder: reminder);
    await targets.save(original);

    final UpdateMainTargetPlanResult result = await update.execute(
      mainTargetId: 1,
      vision: '  音読できる自分  ',
      planStartOn: later,
      nowUtc: beforeStart,
      utcOffset: Duration.zero,
    );

    expect(result.saved, isTrue);
    expect(result.overlap, isNull);
    final MainTarget stored = (await targets.findById(1))!;
    expect(stored.vision, '音読できる自分');
    expect(stored.subTargets.single.vision, '章を読み終える');
    expect(stored.sections[0].action.startOn, later);
    expect(stored.sections[0].action.definition.content, '1ページ読む');
    expect(stored.sections[0].consecutiveCount.value, 4);
    expect(stored.sections[0].action.reminder!.id, 11);
    expect(
      stored.sections[0].action.reminder!.notifyAt,
      DateTime.utc(2026, 12, 1, 8, 30),
    );
    expect(
      notifyAt.isBefore(stored.sections[0].action.reminder!.notifyAt),
      isTrue,
    );
    expect(stored.sections[1].action.startOn, _secondStart);
    expect(stored.sections[1].action.definition.content, 'もっと読む');
  });

  test('rejects a blank vision without saving', () async {
    await targets.save(_ladder());

    expect(
      () => update.execute(
        mainTargetId: 1,
        vision: '   ',
        planStartOn: later,
        nowUtc: beforeStart,
        utcOffset: Duration.zero,
      ),
      throwsA(
        isA<UpdateMainTargetPlanException>().having(
          (UpdateMainTargetPlanException error) => error.failure,
          'failure',
          UpdateMainTargetPlanFailure.emptyVision,
        ),
      ),
    );
    expect((await targets.findById(1))!.vision, '毎日読む');
  });

  test('reports a missing target', () async {
    expect(
      () => update.execute(
        mainTargetId: 9,
        vision: '音読できる自分',
        planStartOn: later,
        nowUtc: beforeStart,
        utcOffset: Duration.zero,
      ),
      throwsA(
        isA<UpdateMainTargetPlanException>().having(
          (UpdateMainTargetPlanException error) => error.failure,
          'failure',
          UpdateMainTargetPlanFailure.missing,
        ),
      ),
    );
  });

  test(
    'waits for overlap acknowledgement and ignores text-only plans',
    () async {
      await targets.save(_ladder());
      await targets.save(
        MainTarget(
          id: 2,
          userId: 1,
          vision: '歩く',
          subTargets: const <SubTarget>[],
          sections: <Section>[
            sampleFinalSection(id: 21, stage: 1, actionId: 21),
          ],
          status: TargetStatus.inProgress,
        ),
      );

      final UpdateMainTargetPlanResult blocked = await update.execute(
        mainTargetId: 1,
        vision: '音読できる自分',
        planStartOn: later,
        nowUtc: beforeStart,
        utcOffset: Duration.zero,
      );
      expect(blocked.saved, isFalse);
      expect(blocked.overlap, isNotNull);
      expect((await targets.findById(1))!.vision, '毎日読む');

      final UpdateMainTargetPlanResult kept = await update.execute(
        mainTargetId: 1,
        vision: '音読できる自分',
        planStartOn: later,
        nowUtc: beforeStart,
        utcOffset: Duration.zero,
        acknowledgeOverlap: true,
      );
      expect(kept.saved, isTrue);
      expect(
        (await targets.findById(1))!.sections[1].action.startOn,
        _secondStart,
      );

      await targets.save(
        _ladder(vision: '文章で始める', firstDefinition: textDefinition()),
      );
      final UpdateMainTargetPlanResult textPlan = await update.execute(
        mainTargetId: 1,
        vision: '文章のまま',
        planStartOn: later,
        nowUtc: beforeStart,
        utcOffset: Duration.zero,
      );
      expect(textPlan.saved, isTrue);
      expect(textPlan.overlap, isNull);
      expect((await targets.findById(1))!.sections[0].action.startOn, later);
    },
  );

  test('a started stage 1 moves only its next scheduled date', () async {
    await targets.save(_ladder());
    final DateTime started = DateTime.utc(2026, 10, 15, 12);
    final CalendarDate resume = CalendarDate(year: 2026, month: 10, day: 25);

    final UpdateMainTargetPlanResult result = await update.execute(
      mainTargetId: 1,
      vision: '毎日読む',
      planStartOn: resume,
      nowUtc: started,
      utcOffset: Duration.zero,
      acknowledgeOverlap: true,
    );

    expect(result.saved, isTrue);
    final Section first = (await targets.findById(1))!.sections[0];
    expect(first.action.startOn, sampleDate());
    expect(first.action.anchorOn, resume);
    expect(first.consecutiveCount.value, 4);
    expect(sessions.stored.single.executedOn, sampleDate());
    expect(sessions.stored.single.status, ScheduledActionStatus.incomplete);

    expect(
      () => update.execute(
        mainTargetId: 1,
        vision: '毎日読む',
        planStartOn: CalendarDate(year: 2026, month: 10, day: 14),
        nowUtc: started,
        utcOffset: Duration.zero,
      ),
      throwsA(
        isA<UpdateMainTargetPlanException>().having(
          (UpdateMainTargetPlanException error) => error.failure,
          'failure',
          UpdateMainTargetPlanFailure.pastDate,
        ),
      ),
    );
  });

  test('a completed stage 1 keeps its date but still takes a vision', () async {
    final MainTarget ladder = _ladder();
    await targets.save(
      ladder.copyWith(
        sections: <Section>[
          ladder.sections[0].copyWith(status: TargetStatus.completed),
          ladder.sections[1].copyWith(status: TargetStatus.inProgress),
        ],
      ),
    );

    expect(
      () => update.execute(
        mainTargetId: 1,
        vision: '音読できる自分',
        planStartOn: later,
        nowUtc: beforeStart,
        utcOffset: Duration.zero,
      ),
      throwsA(
        isA<UpdateMainTargetPlanException>().having(
          (UpdateMainTargetPlanException error) => error.failure,
          'failure',
          UpdateMainTargetPlanFailure.stageClosed,
        ),
      ),
    );

    final UpdateMainTargetPlanResult renamed = await update.execute(
      mainTargetId: 1,
      vision: '音読できる自分',
      nowUtc: beforeStart,
      utcOffset: Duration.zero,
    );
    expect(renamed.saved, isTrue);
    final MainTarget stored = (await targets.findById(1))!;
    expect(stored.vision, '音読できる自分');
    expect(stored.sections[0].action.startOn, sampleDate());
  });

  test('deletes one main target and leaves the others', () async {
    await targets.save(_ladder());
    await targets.save(
      MainTarget(
        id: 2,
        userId: 1,
        vision: '歩く',
        subTargets: const <SubTarget>[],
        sections: <Section>[sampleFinalSection(id: 21, actionId: 21)],
        status: TargetStatus.inProgress,
      ),
    );

    await remove.execute(1);

    expect(await targets.findById(1), isNull);
    expect((await targets.findById(2))!.vision, '歩く');
  });
}

final CalendarDate _secondStart = CalendarDate(year: 2026, month: 11, day: 1);

MainTarget _ladder({
  String vision = '毎日読む',
  ActionDefinition? firstDefinition,
  ReminderNotification? reminder,
}) {
  final ActionDefinition definition =
      firstDefinition ??
      timedDefinition(
        notificationEnabled: reminder != null,
        remindLeadTime: reminder == null ? null : RemindLeadTime(minutes: 30),
      );
  final SubTarget sub = SubTarget(
    id: 10,
    vision: '章を読み終える',
    goalConsecutiveCount: 3,
  );
  return MainTarget(
    id: 1,
    userId: 1,
    vision: vision,
    subTargets: <SubTarget>[sub],
    sections: <Section>[
      Section.towardSubTarget(
        id: 11,
        stage: Stage(value: 1),
        destinationSubTargetId: sub.id,
        action: Action(
          id: 11,
          startOn: sampleDate(),
          definition: definition,
          reminder: reminder,
        ),
        consecutiveCount: ConsecutiveCount(value: 4),
        status: TargetStatus.inProgress,
      ),
      Section.towardMainTarget(
        id: 12,
        stage: Stage(value: 2),
        action: Action(
          id: 12,
          startOn: _secondStart,
          definition: timedDefinition().copyWith(content: 'もっと読む'),
        ),
        status: TargetStatus.incomplete,
      ),
    ],
    status: TargetStatus.inProgress,
  );
}

final class _MemorySessions implements ScheduledSessionRepository {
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

final class _MemoryTargets implements MainTargetRepository {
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
