import 'package:ayumion/features/main_target/application/morning_exercise_main_target.dart';
import 'package:ayumion/features/main_target/application/sync_reminders.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_command.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/domain/services/session_rules.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

void main() {
  test(
    'a completed day before its reminder moves the reservation forward',
    () async {
      final MainTarget target = morningExerciseMainTarget();
      final Section walk = target.sections.first;
      final CalendarDate first = CalendarDate(year: 2026, month: 1, day: 1);
      final CalendarDate second = CalendarDate(year: 2026, month: 1, day: 2);
      final _Sessions sessions = _Sessions(<ScheduledSession>[
        _completed(walk, first, 1),
      ]);
      final _Scheduler scheduler = _Scheduler();
      final SyncReminders sync = _reminders(
        targets: <MainTarget>[target],
        sessions: sessions,
        scheduler: scheduler,
      );
      final DateTime at = DateTime(2026, 1, 1, 5);
      await _execute(sync, at);

      final ReminderDispatch reserved = _for(scheduler.pending, walk.action.id);
      expect(reserved.notifyAt, _notifyAt(second, at.timeZoneOffset));
      expect(
        reserved.payload,
        reminderPayload(actionId: walk.action.id, executedOn: second),
      );
      expect(
        scheduler.pending.map((ReminderDispatch item) => item.payload),
        isNot(
          contains(
            reminderPayload(actionId: walk.action.id, executedOn: first),
          ),
        ),
      );
      expect(
        _for(scheduler.pending, walk.action.id + 1).notifyAt,
        _notifyAt(
          CalendarDate(year: 2026, month: 1, day: 6),
          at.timeZoneOffset,
        ),
      );

      await sessions.save(_completed(walk, second, 2));
      await _execute(sync, at);
      final CalendarDate third = CalendarDate(year: 2026, month: 1, day: 3);
      expect(
        _for(scheduler.pending, walk.action.id).notifyAt,
        _notifyAt(third, at.timeZoneOffset),
      );
      expect(
        _for(scheduler.pending, walk.action.id).payload,
        reminderPayload(actionId: walk.action.id, executedOn: third),
      );
    },
  );

  test(
    'undoing a completion reserves that day when it is next again',
    () async {
      final MainTarget target = morningExerciseMainTarget();
      final Section walk = target.sections.first;
      final CalendarDate day = CalendarDate(year: 2026, month: 1, day: 1);
      final ScheduledSession completed = _completed(walk, day, 1);
      final _Sessions sessions = _Sessions(<ScheduledSession>[completed]);
      final _Scheduler scheduler = _Scheduler();
      final SyncReminders sync = _reminders(
        targets: <MainTarget>[target],
        sessions: sessions,
        scheduler: scheduler,
      );
      final DateTime at = DateTime(2026, 1, 1, 5);
      await _execute(sync, at);
      expect(
        _for(scheduler.pending, walk.action.id).notifyAt,
        _notifyAt(
          CalendarDate(year: 2026, month: 1, day: 2),
          at.timeZoneOffset,
        ),
      );

      await sessions.save(const SessionRules().markIncomplete(completed));
      await _execute(sync, at);
      final ReminderDispatch restored = _for(scheduler.pending, walk.action.id);
      expect(restored.notifyAt, _notifyAt(day, at.timeZoneOffset));
      expect(
        restored.payload,
        reminderPayload(actionId: walk.action.id, executedOn: day),
      );
    },
  );

  test('a completed main target is left out of the pending list', () async {
    final MainTarget active = morningExerciseMainTarget();
    final MainTarget done = morningExerciseMainTarget(
      id: 2,
      firstSubTargetId: 10,
      firstSectionId: 10,
      firstActionId: 10,
    ).copyWith(status: TargetStatus.completed);
    final _Scheduler scheduler = _Scheduler();
    final DateTime at = DateTime(2026, 1, 1, 5);
    await _execute(
      _reminders(
        targets: <MainTarget>[done, active],
        sessions: _Sessions(<ScheduledSession>[]),
        scheduler: scheduler,
      ),
      at,
    );

    expect(
      scheduler.pending.map((ReminderDispatch item) => item.notificationId),
      <int>[active.sections.first.action.id, active.sections[1].action.id],
    );
  });

  test(
    'an in-progress main target still reserves each enabled section',
    () async {
      final MainTarget source = morningExerciseMainTarget();
      final MainTarget target = source.copyWith(
        sections: <Section>[
          source.sections.first.copyWith(status: TargetStatus.completed),
          ...source.sections.skip(1),
        ],
      );
      final _Scheduler scheduler = _Scheduler();
      final DateTime at = DateTime(2026, 1, 1, 5);
      await _execute(
        _reminders(
          targets: <MainTarget>[target],
          sessions: _Sessions(<ScheduledSession>[]),
          scheduler: scheduler,
        ),
        at,
      );

      expect(target.status, TargetStatus.inProgress);
      expect(scheduler.pending, hasLength(2));
      expect(
        _for(scheduler.pending, 1).notifyAt,
        _notifyAt(
          CalendarDate(year: 2026, month: 1, day: 1),
          at.timeZoneOffset,
        ),
      );
      expect(
        _for(scheduler.pending, 2).notifyAt,
        _notifyAt(
          CalendarDate(year: 2026, month: 1, day: 6),
          at.timeZoneOffset,
        ),
      );
    },
  );
}

SyncReminders _reminders({
  required List<MainTarget> targets,
  required _Sessions sessions,
  required _Scheduler scheduler,
}) {
  return SyncReminders(_Users(), _Targets(targets), sessions, scheduler);
}

Future<void> _execute(SyncReminders sync, DateTime at) {
  return sync.execute(nowUtc: at.toUtc(), utcOffset: at.timeZoneOffset);
}

DateTime _notifyAt(CalendarDate day, Duration utcOffset) {
  return wallClockToUtc(day, ClockTime(hour: 5, minute: 30), utcOffset);
}

ReminderDispatch _for(List<ReminderDispatch> pending, int actionId) {
  return pending.singleWhere(
    (ReminderDispatch item) => item.notificationId == actionId,
  );
}

ScheduledSession _completed(Section section, CalendarDate day, int id) {
  const SessionRules rules = SessionRules();
  return rules.markCompleted(
    rules.project(
      id: id,
      userId: 1,
      sectionId: section.id,
      actionId: section.action.id,
      definition: section.action.definition,
      executedOn: day,
    ),
    path: ActionCompletionPath.app,
  );
}

final class _Users implements UserRepository {
  @override
  Future<User> ensureCurrent() async => User(id: 1, timezone: 'UTC');

  @override
  Future<User?> findCurrent() async => User(id: 1, timezone: 'UTC');
}

final class _Targets implements MainTargetRepository {
  _Targets(this.stored);

  final List<MainTarget> stored;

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
    return <MainTarget>[
      for (final MainTarget target in stored)
        if (target.userId == userId) target,
    ];
  }

  @override
  Future<void> save(MainTarget target) async {
    stored.removeWhere((MainTarget item) => item.id == target.id);
    stored.add(target);
  }
}

final class _Sessions implements ScheduledSessionRepository {
  _Sessions(List<ScheduledSession> initial)
    : stored = List<ScheduledSession>.of(initial);

  final List<ScheduledSession> stored;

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
    return <ScheduledSession>[
      for (final ScheduledSession session in stored)
        if (session.userId == userId) session,
    ];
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

final class _Scheduler implements ReminderScheduler {
  List<ReminderDispatch> pending = <ReminderDispatch>[];

  @override
  Future<void> replace(List<ReminderDispatch> pending) async {
    this.pending = List<ReminderDispatch>.of(pending);
  }

  @override
  void setOnCommand(void Function(ReminderCommand command)? onCommand) {}

  @override
  void useLabels({
    required String start,
    required String complete,
    required String channelName,
    required String channelDescription,
  }) {}
}
