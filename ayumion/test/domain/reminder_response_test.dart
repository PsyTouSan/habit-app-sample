import 'package:ayumion/features/main_target/application/morning_exercise_main_target.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_command.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/application/execute_session.dart';
import 'package:ayumion/features/scheduled_session/application/respond_to_reminder.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

void main() {
  test('payload round trip keeps the action and the day', () {
    final CalendarDate day = CalendarDate(year: 2026, month: 1, day: 1);
    final String payload = reminderPayload(actionId: 1, executedOn: day);
    final ReminderCommand? opened = reminderCommandFrom(
      actionId: null,
      payload: payload,
    );
    final ReminderCommand? completed = reminderCommandFrom(
      actionId: reminderCompleteActionId,
      payload: payload,
    );
    expect(opened?.kind, ReminderCommandKind.open);
    expect(opened?.actionId, 1);
    expect(opened?.executedOn, day);
    expect(completed?.kind, ReminderCommandKind.complete);
    expect(reminderCommandFrom(actionId: null, payload: 'nope'), isNull);
  });

  test('notification complete stores the notification path', () async {
    final _Users users = _Users();
    final _Targets targets = _Targets()..stored.add(morningExerciseMainTarget());
    final _Sessions sessions = _Sessions();
    final RespondToReminder respond = RespondToReminder(
      users,
      targets,
      ExecuteSession(targets, sessions),
    );
    final DateTime at = DateTime(2026, 1, 1, 6, 30);
    await respond.complete(
      actionId: 1,
      executedOn: CalendarDate(year: 2026, month: 1, day: 1),
      nowUtc: at.toUtc(),
      utcOffset: at.timeZoneOffset,
    );
    expect(sessions.stored, hasLength(1));
    expect(sessions.stored.single.completionPath, ActionCompletionPath.notification);
    expect(sessions.stored.single.status, ScheduledActionStatus.completed);
    expect(
      sessions.stored.single.definition.content,
      '毎朝5分歩く',
    );

    final int? sessionId = await respond.open(
      actionId: 1,
      executedOn: CalendarDate(year: 2026, month: 1, day: 1),
    );
    expect(sessionId, isNull);
  });
}

final class _Users implements UserRepository {
  @override
  Future<User> ensureCurrent() async => User(id: 1, timezone: 'UTC');

  @override
  Future<User?> findCurrent() async => User(id: 1, timezone: 'UTC');
}

final class _Targets implements MainTargetRepository {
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
