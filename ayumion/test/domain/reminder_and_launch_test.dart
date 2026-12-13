import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/features/scheduled_session/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

void main() {
  const ReminderPlanner planner = ReminderPlanner();
  const SessionRules sessions = SessionRules();
  const Duration tokyo = Duration(hours: 9);

  test(
    'lead time and clock time choose different instants, and off stays empty',
    () {
      final Action lead = sampleAction(
        definition: timedDefinition(
          notificationEnabled: true,
          remindLeadTime: RemindLeadTime(minutes: 30),
        ),
      );
      final DateTime before = DateTime.utc(2026, 10, 14, 23);
      expect(
        planner.nextNotifyAt(action: lead, nowUtc: before, utcOffset: tokyo),
        DateTime.utc(2026, 10, 14, 23, 30),
      );
      final DateTime afterLead = DateTime.utc(2026, 10, 14, 23, 45);
      expect(
        planner.nextNotifyAt(action: lead, nowUtc: afterLead, utcOffset: tokyo),
        DateTime.utc(2026, 10, 15, 23, 30),
      );

      final Action early = sampleAction(
        definition: timedDefinition(
          start: clock(0, 10),
          end: clock(0, 40),
          notificationEnabled: true,
          remindLeadTime: RemindLeadTime(minutes: 30),
        ),
      );
      expect(
        notificationUtc(
          definition: early.definition,
          executedOn: sampleDate(),
          utcOffset: tokyo,
        ),
        DateTime.utc(2026, 10, 14, 14, 40),
      );

      final Action byClock = sampleAction(
        definition: textDefinition(
          notificationEnabled: true,
          notificationTime: clock(8),
        ),
      );
      expect(
        planner.nextNotifyAt(
          action: byClock,
          nowUtc: DateTime.utc(2026, 10, 14, 22),
          utcOffset: tokyo,
        ),
        DateTime.utc(2026, 10, 14, 23),
      );

      final Action silent = sampleAction();
      expect(
        planner.nextNotifyAt(action: silent, nowUtc: before, utcOffset: tokyo),
        isNull,
      );
      expect(
        () => planner.plan(
          id: 1,
          action: silent,
          state: _state(stage: 1, consecutive: 0, numerator: 0, denominator: 0),
          nowUtc: before,
          utcOffset: tokyo,
        ),
        throwsA(isA<DomainInvariantException>()),
      );
    },
  );

  test('reminder copy is rebuilt from the current state', () {
    final Action action = sampleAction(
      definition: timedDefinition(
        notificationEnabled: true,
        remindLeadTime: RemindLeadTime(),
      ),
    );
    final CurrentState low = _state(
      stage: 1,
      consecutive: 0,
      numerator: 0,
      denominator: 7,
    );
    final CurrentState high = _state(
      stage: 2,
      consecutive: 3,
      numerator: 10,
      denominator: 14,
    );
    final ReminderNotification first = planner.plan(
      id: 4,
      action: action,
      state: low,
      nowUtc: DateTime.utc(2026, 10, 14, 23),
      utcOffset: tokyo,
    );
    final ReminderNotification second = planner.plan(
      id: 4,
      action: action,
      state: high,
      nowUtc: DateTime.utc(2026, 10, 14, 23),
      utcOffset: tokyo,
    );
    expect(first.actionId, action.id);
    expect(first.title, '1ページ読む');
    expect(first.body, planner.bodyFor(low));
    expect(second.body, isNot(first.body));
    expect(second.body, contains('2'));
    expect(second.body, contains('10/14'));
  });

  test('launch opens the action during the window or after it has started', () {
    final ScheduledSession overnight = sessions.project(
      id: 1,
      userId: 1,
      sectionId: 1,
      actionId: 1,
      definition: timedDefinition(start: clock(23, 30), end: clock(0, 30)),
      executedOn: sampleDate(),
    );
    final List<ScheduledSession> planned = <ScheduledSession>[overnight];
    expect(
      launchSessionIdAt(
        nowUtc: DateTime.utc(2026, 10, 15, 14),
        sessions: planned,
        utcOffset: tokyo,
      ),
      isNull,
    );
    expect(
      launchSessionIdAt(
        nowUtc: DateTime.utc(2026, 10, 15, 15, 10),
        sessions: planned,
        utcOffset: tokyo,
      ),
      1,
    );
    expect(
      launchSessionIdAt(
        nowUtc: DateTime.utc(2026, 10, 15, 15, 30),
        sessions: planned,
        utcOffset: tokyo,
      ),
      isNull,
    );

    final ScheduledSession started = sessions.markStarted(
      sessions.project(
        id: 2,
        userId: 1,
        sectionId: 2,
        actionId: 2,
        definition: timedDefinition(),
        executedOn: sampleDate(),
      ),
    );
    expect(
      launchSessionIdAt(
        nowUtc: DateTime.utc(2026, 10, 15, 1),
        sessions: <ScheduledSession>[overnight, started],
        utcOffset: tokyo,
      ),
      2,
    );

    final ScheduledSession done = sessions.markCompleted(
      overnight,
      path: ActionCompletionPath.app,
    );
    expect(
      launchSessionIdAt(
        nowUtc: DateTime.utc(2026, 10, 15, 15, 10),
        sessions: <ScheduledSession>[done],
        utcOffset: tokyo,
      ),
      isNull,
    );

    final ScheduledSession text = sessions.project(
      id: 3,
      userId: 1,
      sectionId: 3,
      actionId: 3,
      definition: textDefinition(),
      executedOn: sampleDate(),
    );
    expect(
      launchSessionIdAt(
        nowUtc: DateTime.utc(2026, 10, 15, 3),
        sessions: <ScheduledSession>[text],
        utcOffset: tokyo,
      ),
      isNull,
    );
  });
}

CurrentState _state({
  required int stage,
  required int consecutive,
  required int numerator,
  required int denominator,
}) {
  return CurrentState(
    mainTargetId: 1,
    consecutiveCount: ConsecutiveCount(value: consecutive),
    stage: Stage(value: stage),
    achievementRatio: AchievementRatio(
      numerator: numerator,
      denominator: denominator,
    ),
  );
}
