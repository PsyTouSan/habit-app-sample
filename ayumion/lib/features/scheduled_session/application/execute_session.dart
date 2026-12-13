import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/progress_tracker.dart';
import 'package:ayumion/features/scheduled_session/application/revise_action.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/domain/services/session_rules.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 開始・中断・完了・定義の置換を拒否した理由。
enum SessionCommandFailure {
  /// 対象の予定または区間が無い。
  missing,

  /// 完了済みの予定は、開始にも中断にもできない。
  alreadyCompleted,
}

/// 開始・中断・完了・定義の置換を拒否した。
final class SessionCommandException implements Exception {
  const SessionCommandException(this.failure);

  final SessionCommandFailure failure;

  @override
  String toString() => 'SessionCommandException(${failure.name})';
}

/// 1回分の開始、中断、完了と、今後のアクション定義の置換。
///
/// 中断では締め切り超過も救済も数えない。完了経路はアプリ。
final class ExecuteSession {
  const ExecuteSession(this._targets, this._sessions);

  final MainTargetRepository _targets;
  final ScheduledSessionRepository _sessions;

  /// その日の予定を着手にする。無ければ作り、未完了なら定義をいまの内容にする。
  Future<ScheduledSession> start({
    required int mainTargetId,
    required int sectionId,
    required CalendarDate executedOn,
  }) async {
    final MainTarget target = await _requireTarget(_targets, mainTargetId);
    final Section section = _requireSection(target, sectionId);
    if (section.status != TargetStatus.inProgress) {
      throw const SessionCommandException(SessionCommandFailure.missing);
    }
    final List<ScheduledSession> owned = await _sessions.findByUserId(
      target.userId,
    );
    ScheduledSession? existing;
    var maxId = 0;
    for (final ScheduledSession session in owned) {
      if (session.id > maxId) {
        maxId = session.id;
      }
      if (session.sectionId == sectionId && session.executedOn == executedOn) {
        existing = session;
      }
    }
    if (existing?.status == ScheduledActionStatus.completed) {
      throw const SessionCommandException(
        SessionCommandFailure.alreadyCompleted,
      );
    }
    final ScheduledSession base = existing == null
        ? const SessionRules().project(
            id: maxId + 1,
            userId: target.userId,
            sectionId: section.id,
            actionId: section.action.id,
            definition: section.action.definition,
            executedOn: executedOn,
          )
        : _withDefinition(existing, section.action.definition);
    final ScheduledSession started = const SessionRules().markStarted(base);
    await _sessions.save(started);
    return started;
  }

  /// 着手を未完了へ戻す。連続回数は変えない。
  Future<void> interrupt({required int sessionId}) async {
    final ScheduledSession session = await _requireSession(
      _sessions,
      sessionId,
    );
    if (session.status != ScheduledActionStatus.started) {
      throw const SessionCommandException(SessionCommandFailure.missing);
    }
    await _sessions.save(const SessionRules().markIncomplete(session));
  }

  /// アプリ内の完了として記録し、進行中の区間の連続回数を1進める。
  Future<void> complete({
    required int sessionId,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    final ScheduledSession session = await _requireSession(
      _sessions,
      sessionId,
    );
    final int? sectionId = session.sectionId;
    if (sectionId == null ||
        session.status == ScheduledActionStatus.completed) {
      throw const SessionCommandException(
        SessionCommandFailure.alreadyCompleted,
      );
    }
    final List<MainTarget> targets = await _targets.findByUserId(
      session.userId,
    );
    MainTarget? owner;
    for (final MainTarget target in targets) {
      for (final Section section in target.sections) {
        if (section.id == sectionId) {
          owner = target;
        }
      }
    }
    if (owner == null) {
      throw const SessionCommandException(SessionCommandFailure.missing);
    }
    final ScheduledSession completed = const SessionRules().markCompleted(
      session,
      path: ActionCompletionPath.app,
    );
    final ProgressResult result = const ProgressTracker().recordCompletion(
      owner,
      sectionId: sectionId,
      today: calendarDateAt(nowUtc, utcOffset),
    );
    await _sessions.save(completed);
    await _targets.save(result.mainTarget);
  }

  /// その予定日を完了にする。行が無ければいまの定義で作り、既に完了なら何もしない。
  Future<void> completeOccurrence({
    required int mainTargetId,
    required int sectionId,
    required CalendarDate executedOn,
    required DateTime nowUtc,
    required Duration utcOffset,
    required ActionCompletionPath path,
  }) async {
    final MainTarget target = await _requireTarget(_targets, mainTargetId);
    final Section section = _requireSection(target, sectionId);
    if (section.status != TargetStatus.inProgress) {
      throw const SessionCommandException(SessionCommandFailure.missing);
    }
    final List<ScheduledSession> owned = await _sessions.findByUserId(
      target.userId,
    );
    ScheduledSession? existing;
    var maxId = 0;
    for (final ScheduledSession session in owned) {
      if (session.id > maxId) {
        maxId = session.id;
      }
      if (session.sectionId == sectionId && session.executedOn == executedOn) {
        existing = session;
      }
    }
    if (existing?.status == ScheduledActionStatus.completed) {
      return;
    }
    final ScheduledSession base = existing == null
        ? const SessionRules().project(
            id: maxId + 1,
            userId: target.userId,
            sectionId: section.id,
            actionId: section.action.id,
            definition: section.action.definition,
            executedOn: executedOn,
          )
        : _withDefinition(existing, section.action.definition);
    final ScheduledSession completed = const SessionRules().markCompleted(
      base,
      path: path,
    );
    final ProgressResult result = const ProgressTracker().recordCompletion(
      target,
      sectionId: sectionId,
      today: calendarDateAt(nowUtc, utcOffset),
    );
    await _sessions.save(completed);
    await _targets.save(result.mainTarget);
  }

  /// 今後の定義一式を、区間の状態ごとのルールで置き換える。
  ///
  /// [startOn] は、未実施の区間では開始日、進行中の区間では次回の予定日。
  /// 拒否したときは [ReviseActionException] を投げる。
  Future<ReplaceDefinitionResult> replaceDefinition({
    required int mainTargetId,
    required int actionId,
    required ActionDefinition definition,
    required int goalConsecutiveCount,
    required DateTime nowUtc,
    required Duration utcOffset,
    CalendarDate? startOn,
    bool confirmGoalReached = false,
    bool shiftFollowing = false,
    bool acknowledgeOverlap = false,
  }) {
    return ReviseAction(_targets, _sessions).execute(
      mainTargetId: mainTargetId,
      actionId: actionId,
      definition: definition,
      goalConsecutiveCount: goalConsecutiveCount,
      startOn: startOn,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
      confirmGoalReached: confirmGoalReached,
      shiftFollowing: shiftFollowing,
      acknowledgeOverlap: acknowledgeOverlap,
    );
  }
}

Future<MainTarget> _requireTarget(
  MainTargetRepository targets,
  int mainTargetId,
) async {
  final MainTarget? target = await targets.findById(mainTargetId);
  if (target == null) {
    throw const SessionCommandException(SessionCommandFailure.missing);
  }
  return target;
}

Section _requireSection(MainTarget target, int sectionId) {
  for (final Section section in target.sections) {
    if (section.id == sectionId) {
      return section;
    }
  }
  throw const SessionCommandException(SessionCommandFailure.missing);
}

Future<ScheduledSession> _requireSession(
  ScheduledSessionRepository sessions,
  int sessionId,
) async {
  final ScheduledSession? session = await sessions.findById(sessionId);
  if (session == null) {
    throw const SessionCommandException(SessionCommandFailure.missing);
  }
  return session;
}

ScheduledSession _withDefinition(
  ScheduledSession session,
  ActionDefinition definition,
) {
  final ActionTimeRange? range = definition.timeRange;
  return session.copyWith(
    definition: definition,
    startTime: range?.start,
    completionTime: range?.end,
  );
}
