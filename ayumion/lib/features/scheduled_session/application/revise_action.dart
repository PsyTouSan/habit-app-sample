import 'package:ayumion/features/main_target/domain/models/current_state.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_notification.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/achievement_calculator.dart';
import 'package:ayumion/features/main_target/domain/services/action_revision_policy.dart';
import 'package:ayumion/features/main_target/domain/services/reminder_planner.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/features/scheduled_session/application/action_board.dart';
import 'package:ayumion/features/scheduled_session/application/apply_due_relief.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/domain/services/session_rules.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// アクションの途中変更を拒否した理由。
enum ReviseActionFailure {
  /// 対象のメインターゲットまたはアクションが無い。
  missing,

  /// 完了した区間の開始日・頻度・目標連続回数は変えられない。
  sectionClosed,

  /// 開始日が今日より前、または N が連続回数より小さいなど、ルールに合わない。
  invalidRevision,
}

/// アクションの途中変更を拒否した。
final class ReviseActionException implements Exception {
  const ReviseActionException(this.failure);

  final ReviseActionFailure failure;

  @override
  String toString() => 'ReviseActionException(${failure.name})';
}

/// 定義を置き換えたか、了承前の確認や時刻の重なりで止めたか。
final class ReplaceDefinitionResult {
  const ReplaceDefinitionResult({
    required this.saved,
    this.goalConfirmationRequired = false,
    this.overlap,
  });

  final bool saved;

  /// N を連続回数と同じにしたので、区間の達成を了承してもらう必要がある。
  final bool goalConfirmationRequired;
  final ActionScheduleWarning? overlap;
}

/// アクション1件の途中変更を、区間の状態ごとのルールで保存する。
///
/// 先に今日までの締め切り超過を変更前の定義で折り込む。進行中の区間で開始日か頻度が
/// 変わるなら、記録の無い過去の予定日を変更前の定義で未完了として残す。
/// 通知オンなら、新しい予定でリマインダーを作り直す。
final class ReviseAction {
  const ReviseAction(this._targets, this._sessions);

  final MainTargetRepository _targets;
  final ScheduledSessionRepository _sessions;

  /// [definition] と [goalConsecutiveCount] が null なら、折り込み後のいまの値を使う。
  /// [startOn] は、未実施の区間では開始日、進行中の区間では次回の予定日。
  /// [finish] は、保存する直前のメインターゲットに、ほかの変更を重ねる。
  Future<ReplaceDefinitionResult> execute({
    required int mainTargetId,
    required int actionId,
    required DateTime nowUtc,
    required Duration utcOffset,
    ActionDefinition? definition,
    int? goalConsecutiveCount,
    CalendarDate? startOn,
    bool confirmGoalReached = false,
    bool shiftFollowing = false,
    bool acknowledgeOverlap = false,
    MainTarget Function(MainTarget revised)? finish,
  }) async {
    final MainTarget stored = await _requireTarget(mainTargetId);
    await ApplyDueRelief(
      _targets,
      _sessions,
    ).apply(userId: stored.userId, nowUtc: nowUtc, utcOffset: utcOffset);
    final MainTarget target = await _requireTarget(mainTargetId);
    final Section? section = _sectionOfAction(target, actionId);
    if (section == null) {
      throw const ReviseActionException(ReviseActionFailure.missing);
    }
    final CalendarDate today = calendarDateAt(nowUtc, utcOffset);
    const ActionRevisionPolicy policy = ActionRevisionPolicy();
    final ActionDefinition proposed = definition ?? section.action.definition;
    final ActionRevisionOutcome outcome;
    try {
      outcome = policy.revise(
        target,
        actionId: actionId,
        revision: ActionRevision(
          definition: proposed,
          goalConsecutiveCount:
              goalConsecutiveCount ?? goalConsecutiveCountOf(target, section),
          startOn: startOn,
          confirmGoalReached: confirmGoalReached,
          shiftFollowing: shiftFollowing,
        ),
        today: today,
      );
    } on DomainInvariantException {
      throw ReviseActionException(
        policy.phaseOf(section, today: today) == RevisionPhase.closed
            ? ReviseActionFailure.sectionClosed
            : ReviseActionFailure.invalidRevision,
      );
    }
    if (outcome.goalConfirmationRequired) {
      return const ReplaceDefinitionResult(
        saved: false,
        goalConfirmationRequired: true,
      );
    }
    final List<MainTarget> all = await _targets.findByUserId(target.userId);
    if (!acknowledgeOverlap) {
      final ActionScheduleWarning? warning = scheduleWarning(
        mainTargetId: target.id,
        actionId: actionId,
        startOn: _sectionOfAction(
          outcome.mainTarget,
          actionId,
        )!.action.anchorOn,
        proposed: proposed,
        targets: all,
      );
      if (warning != null) {
        return ReplaceDefinitionResult(saved: false, overlap: warning);
      }
    }
    await _freeze(userId: target.userId, outcome: outcome, actionId: actionId);
    final MainTarget reminded = _withReminder(
      outcome.mainTarget,
      actionId: actionId,
      previous: section.action.reminder,
      all: all,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
    );
    await _targets.save(finish == null ? reminded : finish(reminded));
    return const ReplaceDefinitionResult(saved: true);
  }

  Future<MainTarget> _requireTarget(int mainTargetId) async {
    final MainTarget? target = await _targets.findById(mainTargetId);
    if (target == null) {
      throw const ReviseActionException(ReviseActionFailure.missing);
    }
    return target;
  }

  /// 変更前の予定日のうち記録の無い日を、変更前の定義で未完了として保存する。
  Future<void> _freeze({
    required int userId,
    required ActionRevisionOutcome outcome,
    required int actionId,
  }) async {
    if (outcome.frozenDates.isEmpty) {
      return;
    }
    final List<ScheduledSession> owned = await _sessions.findByUserId(userId);
    var maxId = 0;
    final Set<CalendarDate> recorded = <CalendarDate>{};
    for (final ScheduledSession session in owned) {
      if (session.id > maxId) {
        maxId = session.id;
      }
      if (session.sectionId == outcome.sectionId) {
        recorded.add(session.executedOn);
      }
    }
    for (final CalendarDate date in outcome.frozenDates) {
      if (recorded.contains(date)) {
        continue;
      }
      maxId += 1;
      await _sessions.save(
        const SessionRules().project(
          id: maxId,
          userId: userId,
          sectionId: outcome.sectionId,
          actionId: actionId,
          definition: outcome.previousDefinition,
          executedOn: date,
        ),
      );
    }
  }
}

/// 通知オンなら、新しい起点日と定義で次の1件を作り直す。ID は前のものを使い回す。
MainTarget _withReminder(
  MainTarget target, {
  required int actionId,
  required ReminderNotification? previous,
  required List<MainTarget> all,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final Section section = _sectionOfAction(target, actionId)!;
  if (!section.action.definition.notificationEnabled ||
      section.status == TargetStatus.completed) {
    return target;
  }
  final CurrentState state = const AchievementCalculator().currentStateOf(
    target,
  );
  final ReminderNotification reminder = const ReminderPlanner().plan(
    id: previous?.id ?? _maxId(all) + 1,
    action: section.action,
    state: state,
    nowUtc: nowUtc,
    utcOffset: utcOffset,
  );
  return target.copyWith(
    sections: <Section>[
      for (final Section item in target.sections)
        if (item.id == section.id)
          item.copyWith(action: item.action.copyWith(reminder: reminder))
        else
          item,
    ],
  );
}

int _maxId(List<MainTarget> targets) {
  var maxId = 0;
  void take(int id) {
    if (id > maxId) {
      maxId = id;
    }
  }

  for (final MainTarget target in targets) {
    take(target.id);
    for (final SubTarget subTarget in target.subTargets) {
      take(subTarget.id);
    }
    for (final Section section in target.sections) {
      take(section.id);
      take(section.action.id);
      final ReminderNotification? reminder = section.action.reminder;
      if (reminder != null) {
        take(reminder.id);
      }
    }
  }
  return maxId;
}

Section? _sectionOfAction(MainTarget target, int actionId) {
  for (final Section section in target.sections) {
    if (section.action.id == actionId) {
      return section;
    }
  }
  return null;
}
