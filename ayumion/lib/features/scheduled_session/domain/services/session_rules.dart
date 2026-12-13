import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 予定の展開と、開始・完了・完了取り消し。
final class SessionRules {
  const SessionRules();

  /// その予定日の1回分。定義はその時点のコピーで、状態は未完了。
  ///
  /// 日をまたぐ時間帯でも、実行日は開始時刻の日。
  ScheduledSession project({
    required int id,
    required int userId,
    required int sectionId,
    required int actionId,
    required ActionDefinition definition,
    required CalendarDate executedOn,
  }) {
    final ActionTimeRange? range = definition.timeRange;
    return ScheduledSession(
      id: id,
      userId: userId,
      sectionId: sectionId,
      actionId: actionId,
      definition: definition,
      executedOn: executedOn,
      startTime: range?.start,
      completionTime: range?.end,
      status: ScheduledActionStatus.incomplete,
    );
  }

  ScheduledSession markStarted(ScheduledSession session) {
    if (session.status == ScheduledActionStatus.completed) {
      throw DomainInvariantException('完了した予定は、開始に戻せません。');
    }
    return session.copyWith(status: ScheduledActionStatus.started);
  }

  ScheduledSession markCompleted(
    ScheduledSession session, {
    required ActionCompletionPath path,
  }) {
    return session.copyWith(
      status: ScheduledActionStatus.completed,
      completionPath: path,
    );
  }

  /// 完了を未完了に戻す。完了経路は外す。定義のコピーは残す。
  ScheduledSession markIncomplete(ScheduledSession session) {
    return session.copyWith(
      status: ScheduledActionStatus.incomplete,
      completionPath: null,
    );
  }

  /// 締切を過ぎた未完了。完了済みは数えない。開始前も着手中も、締切後は数える。
  bool countsAsOverdueMiss({
    required ScheduledSession session,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) {
    if (session.status == ScheduledActionStatus.completed) {
      return false;
    }
    return isPastDeadline(
      executedOn: session.executedOn,
      definition: session.definition,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
    );
  }
}
