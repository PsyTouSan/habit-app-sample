import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/progress_tracker.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/domain/services/session_rules.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 振り返りで、この回の記録または取り消しを拒否した理由。
enum ReviewCommandFailure {
  /// 対象の予定または区間が無い。
  missing,

  /// 今日より先の日は、記録も取り消しもしない。
  futureDate,

  /// 完了済みの回は、もう一度記録できない。
  alreadyCompleted,

  /// 完了していない回は、取り消せない。
  notCompleted,
}

/// 振り返りで、この回の記録または取り消しを拒否した。
final class ReviewCommandException implements Exception {
  const ReviewCommandException(this.failure);

  final ReviewCommandFailure failure;

  @override
  String toString() => 'ReviewCommandException(${failure.name})';
}

/// 過去の1回を完了として記録し、またはその完了を取り消す。
///
/// 完了経路は振り返り。今後の定義は変えない。救済は適用しない。
final class ReviewOccurrence {
  const ReviewOccurrence(this._targets, this._sessions);

  final MainTargetRepository _targets;
  final ScheduledSessionRepository _sessions;

  /// その日の回を完了にする。行が無ければ、いまの定義をコピーして作る。
  ///
  /// 既にある行の定義コピーは残す。進行中で連続回数が N 以上なら段を1回進める。
  Future<void> recordCompleted({
    required int mainTargetId,
    required int sectionId,
    required CalendarDate executedOn,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    _rejectFuture(executedOn, nowUtc, utcOffset);
    final MainTarget target = await _targetById(_targets, mainTargetId);
    final Section section = _sectionById(target, sectionId);
    final List<ScheduledSession> owned = await _sessions.findByUserId(
      target.userId,
    );
    final ScheduledSession? existing = _onSection(owned, sectionId, executedOn);
    if (existing?.status == ScheduledActionStatus.completed) {
      throw const ReviewCommandException(ReviewCommandFailure.alreadyCompleted);
    }
    final ScheduledSession base =
        existing ??
        const SessionRules().project(
          id: _nextId(owned),
          userId: target.userId,
          sectionId: section.id,
          actionId: section.action.id,
          definition: section.action.definition,
          executedOn: executedOn,
        );
    await _sessions.save(
      const SessionRules().markCompleted(
        base,
        path: ActionCompletionPath.review,
      ),
    );
    await _targets.save(
      await _closed(
        target,
        sectionId: sectionId,
        nowUtc: nowUtc,
        utcOffset: utcOffset,
      ),
    );
  }

  /// 完了した回を未完了に戻す。連続回数は残った実績から引き直す。
  ///
  /// 既に進んだ N と段は戻さない。定義のコピーは残す。
  Future<void> undoCompleted({
    required int sessionId,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    final ScheduledSession session = await _sessionById(_sessions, sessionId);
    _rejectFuture(session.executedOn, nowUtc, utcOffset);
    if (session.status != ScheduledActionStatus.completed) {
      throw const ReviewCommandException(ReviewCommandFailure.notCompleted);
    }
    final int? sectionId = session.sectionId;
    if (sectionId == null) {
      throw const ReviewCommandException(ReviewCommandFailure.missing);
    }
    final MainTarget target = await _ownerOf(
      _targets,
      session.userId,
      sectionId,
    );
    await _sessions.save(const SessionRules().markIncomplete(session));
    final List<ScheduledSession> fresh = await _sessions.findByUserId(
      target.userId,
    );
    await _targets.save(
      const ProgressTracker().recountStreak(
        target,
        sectionId: sectionId,
        sessions: fresh,
        overdueSessionIds: _overdueIds(
          sessions: fresh,
          sectionId: sectionId,
          nowUtc: nowUtc,
          utcOffset: utcOffset,
        ),
      ),
    );
  }

  Future<MainTarget> _closed(
    MainTarget target, {
    required int sectionId,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    final List<ScheduledSession> fresh = await _sessions.findByUserId(
      target.userId,
    );
    return const ProgressTracker().recountAndCloseGoal(
      target,
      sectionId: sectionId,
      sessions: fresh,
      overdueSessionIds: _overdueIds(
        sessions: fresh,
        sectionId: sectionId,
        nowUtc: nowUtc,
        utcOffset: utcOffset,
      ),
      today: calendarDateAt(nowUtc, utcOffset),
    );
  }
}

void _rejectFuture(
  CalendarDate executedOn,
  DateTime nowUtc,
  Duration utcOffset,
) {
  final CalendarDate today = calendarDateAt(nowUtc, utcOffset);
  if (calendarDayNumber(executedOn) > calendarDayNumber(today)) {
    throw const ReviewCommandException(ReviewCommandFailure.futureDate);
  }
}

Future<MainTarget> _targetById(
  MainTargetRepository targets,
  int mainTargetId,
) async {
  final MainTarget? target = await targets.findById(mainTargetId);
  if (target == null) {
    throw const ReviewCommandException(ReviewCommandFailure.missing);
  }
  return target;
}

Section _sectionById(MainTarget target, int sectionId) {
  for (final Section section in target.sections) {
    if (section.id == sectionId) {
      return section;
    }
  }
  throw const ReviewCommandException(ReviewCommandFailure.missing);
}

Future<ScheduledSession> _sessionById(
  ScheduledSessionRepository sessions,
  int sessionId,
) async {
  final ScheduledSession? session = await sessions.findById(sessionId);
  if (session == null) {
    throw const ReviewCommandException(ReviewCommandFailure.missing);
  }
  return session;
}

Future<MainTarget> _ownerOf(
  MainTargetRepository targets,
  int userId,
  int sectionId,
) async {
  final List<MainTarget> owned = await targets.findByUserId(userId);
  for (final MainTarget target in owned) {
    for (final Section section in target.sections) {
      if (section.id == sectionId) {
        return target;
      }
    }
  }
  throw const ReviewCommandException(ReviewCommandFailure.missing);
}

ScheduledSession? _onSection(
  List<ScheduledSession> sessions,
  int sectionId,
  CalendarDate executedOn,
) {
  for (final ScheduledSession session in sessions) {
    if (session.sectionId == sectionId && session.executedOn == executedOn) {
      return session;
    }
  }
  return null;
}

int _nextId(List<ScheduledSession> sessions) {
  var maxId = 0;
  for (final ScheduledSession session in sessions) {
    if (session.id > maxId) {
      maxId = session.id;
    }
  }
  return maxId + 1;
}

Set<int> _overdueIds({
  required List<ScheduledSession> sessions,
  required int sectionId,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final Set<int> ids = <int>{};
  for (final ScheduledSession session in sessions) {
    if (session.sectionId != sectionId) {
      continue;
    }
    if (const SessionRules().countsAsOverdueMiss(
      session: session,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
    )) {
      ids.add(session.id);
    }
  }
  return ids;
}
