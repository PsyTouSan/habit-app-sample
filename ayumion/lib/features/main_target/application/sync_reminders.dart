import 'package:ayumion/features/main_target/domain/models/current_state.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_command.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/achievement_calculator.dart';
import 'package:ayumion/features/main_target/domain/services/reminder_planner.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/user/domain/models/user.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 各アクションの次の1件を計算し、端末の予約を置き換える。
///
/// 文面はメインターゲットの現在状況から作り直す。通知オフは予約しない。
/// その予定日が完了済みなら飛ばし、未完了でいま以降の次の予定日を1件だけ予約する。
/// 達成済みのメインターゲットに属するアクションは予約しない。
final class SyncReminders {
  const SyncReminders(
    this._users,
    this._targets,
    this._sessions,
    this._scheduler,
  );

  final UserRepository _users;
  final MainTargetRepository _targets;
  final ScheduledSessionRepository _sessions;
  final ReminderScheduler _scheduler;

  Future<void> execute({
    required DateTime nowUtc,
    required Duration utcOffset,
  }) async {
    final User user = await _users.ensureCurrent();
    final List<MainTarget> targets = await _targets.findByUserId(user.id);
    final List<ScheduledSession> sessions = await _sessions.findByUserId(
      user.id,
    );
    const ReminderPlanner planner = ReminderPlanner();
    const AchievementCalculator calculator = AchievementCalculator();
    final List<ReminderDispatch> pending = <ReminderDispatch>[];
    for (final MainTarget target in targets) {
      if (target.status == TargetStatus.completed) {
        continue;
      }
      final CurrentState state = calculator.currentStateOf(target);
      for (final Section section in target.sections) {
        final NotificationMoment? moment = _nextOpenMoment(
          section: section,
          sessions: sessions,
          nowUtc: nowUtc,
          utcOffset: utcOffset,
        );
        if (moment == null) {
          continue;
        }
        pending.add(
          ReminderDispatch(
            notificationId: section.action.id,
            title: section.action.definition.content,
            body: planner.bodyFor(state),
            notifyAt: moment.notifyAt,
            payload: reminderPayload(
              actionId: section.action.id,
              executedOn: moment.executedOn,
            ),
          ),
        );
      }
    }
    await _scheduler.replace(pending);
  }
}

/// 完了済みの予定日を飛ばし、未完了でいま以降の次の1件を返す。
///
/// 通知オフなら null。判定は、その区間とその予定日の最初の実施行を見る。
NotificationMoment? _nextOpenMoment({
  required Section section,
  required List<ScheduledSession> sessions,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final ActionDefinition definition = section.action.definition;
  NotificationMoment? moment = nextNotificationMoment(
    startOn: section.action.anchorOn,
    definition: definition,
    nowUtc: nowUtc,
    utcOffset: utcOffset,
  );
  var skipped = 0;
  while (moment != null &&
      _completedOn(sessions, section.id, moment.executedOn)) {
    if (skipped >= 10000) {
      throw DomainInvariantException('次の通知時刻を決められません。');
    }
    skipped += 1;
    final CalendarDate date = nextScheduledDate(
      scheduledOn: moment.executedOn,
      interval: definition.interval,
    );
    moment = NotificationMoment(
      executedOn: date,
      notifyAt: notificationUtc(
        definition: definition,
        executedOn: date,
        utcOffset: utcOffset,
      ),
    );
  }
  return moment;
}

bool _completedOn(
  List<ScheduledSession> sessions,
  int sectionId,
  CalendarDate date,
) {
  for (final ScheduledSession session in sessions) {
    if (session.sectionId == sectionId && session.executedOn == date) {
      return session.status == ScheduledActionStatus.completed;
    }
  }
  return false;
}
