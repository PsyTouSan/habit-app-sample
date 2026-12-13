import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/current_state.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_notification.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 次の1件の通知時刻と、現在状況から作り直す文面。
final class ReminderPlanner {
  const ReminderPlanner();

  /// 通知オフなら null。先行時間と通知時間は定義側で片方だけになっている。
  DateTime? nextNotifyAt({
    required Action action,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) {
    return nextNotificationUtc(
      startOn: action.anchorOn,
      definition: action.definition,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
    );
  }

  /// 文面は現在状況の段、連続回数、達成割合から決める。
  String bodyFor(CurrentState state) {
    final AchievementRatio ratio = state.achievementRatio;
    return '段${state.stage.value}、連続${state.consecutiveCount.value}、達成${ratio.numerator}/${ratio.denominator}';
  }

  /// アクションにつき次の1件。通知オフでは作らない。
  ReminderNotification plan({
    required int id,
    required Action action,
    required CurrentState state,
    required DateTime nowUtc,
    required Duration utcOffset,
  }) {
    final DateTime? notifyAt = nextNotifyAt(
      action: action,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
    );
    if (notifyAt == null) {
      throw DomainInvariantException('通知をオフにしたアクションに、リマインダー通知は作れません。');
    }
    return ReminderNotification(
      id: id,
      actionId: action.id,
      title: action.definition.content,
      body: bodyFor(state),
      notifyAt: notifyAt,
    );
  }
}
