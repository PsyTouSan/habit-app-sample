import 'package:ayumion/features/main_target/application/complete_initial_setup.dart';
import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/current_state.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_notification.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/domain/services/achievement_calculator.dart';
import 'package:ayumion/features/main_target/domain/services/action_revision_policy.dart';
import 'package:ayumion/features/main_target/domain/services/reminder_planner.dart';
import 'package:ayumion/features/scheduled_session/application/action_board.dart';
import 'package:ayumion/features/scheduled_session/application/apply_due_relief.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/domain/services/session_rules.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 編集画面からメインターゲット全体を保存できなかった理由。
enum UpdateMainTargetCompositionFailure {
  /// 目指す姿が空白だけ。
  emptyVision,

  /// 対象のメインターゲット、または草案が指す区間が無い。
  missing,

  /// アクションの定義が不変条件を満たさない。
  invalidAction,

  /// 完了した区間の開始日・頻度・目標連続回数は変えられない。
  stageClosed,

  /// 開始日、または次回の予定日が今日より前。
  pastDate,
}

/// 編集内容の保存を拒否した。
final class UpdateMainTargetCompositionException implements Exception {
  const UpdateMainTargetCompositionException(this.failure);

  final UpdateMainTargetCompositionFailure failure;

  @override
  String toString() => 'UpdateMainTargetCompositionException(${failure.name})';
}

/// 保存したか、了承がまだ必要か。
final class UpdateMainTargetCompositionResult {
  const UpdateMainTargetCompositionResult({
    required this.saved,
    this.goalConfirmationRequired = false,
    this.goalOnFinal = false,
    this.overlap,
  });

  final bool saved;

  /// N を連続回数と同じにしたので、達成の了承が要る。
  final bool goalConfirmationRequired;

  /// 了承が要る区間が、メインターゲットへ向かう最終区間か。
  final bool goalOnFinal;

  final ActionScheduleWarning? overlap;
}

/// 編集画面の草案で、保存済みメインターゲットの中身を置き換える。
///
/// 残す区間は、途中変更のルールで定義と日付を更新し、連続回数などの進捗は残す。
/// 消した区間は外し、足した区間は未実施として加える。進行中が無くなったら、
/// 最初の未実施区間を進行中にする。
final class UpdateMainTargetComposition {
  const UpdateMainTargetComposition(this._targets, this._sessions);

  final MainTargetRepository _targets;
  final ScheduledSessionRepository _sessions;

  Future<UpdateMainTargetCompositionResult> execute({
    required int mainTargetId,
    required SetupMainTargetDraft draft,
    required DateTime nowUtc,
    required Duration utcOffset,
    bool acknowledgeOverlap = false,
    bool confirmGoalReached = false,
  }) async {
    if (draft.vision.trim().isEmpty) {
      throw const UpdateMainTargetCompositionException(
        UpdateMainTargetCompositionFailure.emptyVision,
      );
    }
    if (draft.actions.length != draft.subTargets.length + 1) {
      throw const UpdateMainTargetCompositionException(
        UpdateMainTargetCompositionFailure.invalidAction,
      );
    }
    final MainTarget? stored = await _targets.findById(mainTargetId);
    if (stored == null) {
      throw const UpdateMainTargetCompositionException(
        UpdateMainTargetCompositionFailure.missing,
      );
    }
    await ApplyDueRelief(
      _targets,
      _sessions,
    ).apply(userId: stored.userId, nowUtc: nowUtc, utcOffset: utcOffset);
    final MainTarget original = await _require(mainTargetId);
    final Map<int, Section> byAction = <int, Section>{
      for (final Section section in original.sections)
        section.action.id: section,
    };
    _requireIdentities(original, draft, byAction);
    final Map<int, int> previousReminderIds = <int, int>{
      for (final Section section in original.sections)
        if (section.action.reminder != null)
          section.action.id: section.action.reminder!.id,
    };
    final CalendarDate today = calendarDateAt(nowUtc, utcOffset);
    const ActionRevisionPolicy policy = ActionRevisionPolicy();
    MainTarget current = original;
    final List<ActionRevisionOutcome> outcomes = <ActionRevisionOutcome>[];
    for (final SetupActionDraft action in draft.actions) {
      final int? actionId = action.actionId;
      if (actionId == null) {
        continue;
      }
      final Section section = _sectionByAction(current, actionId);
      final ActionRevisionOutcome outcome;
      try {
        outcome = policy.revise(
          current,
          actionId: actionId,
          revision: ActionRevision(
            definition: _definitionOf(action),
            goalConsecutiveCount: action.goalConsecutiveCount,
            startOn: _startChange(section, action),
            confirmGoalReached: confirmGoalReached,
          ),
          today: today,
        );
      } on DomainInvariantException catch (error) {
        throw UpdateMainTargetCompositionException(
          _failureFor(policy.phaseOf(section, today: today), error),
        );
      }
      if (outcome.goalConfirmationRequired) {
        return UpdateMainTargetCompositionResult(
          saved: false,
          goalConfirmationRequired: true,
          goalOnFinal: section.isFinal,
        );
      }
      current = outcome.mainTarget;
      outcomes.add(outcome);
    }

    final List<MainTarget> all = await _targets.findByUserId(current.userId);
    final _IdSource ids = _IdSource(_maxId(all) + 1);
    MainTarget composed;
    try {
      composed = _compose(
        current: current,
        draft: draft,
        ids: ids,
        previousReminderIds: previousReminderIds,
        nowUtc: nowUtc,
        utcOffset: utcOffset,
      );
    } on DomainInvariantException {
      throw const UpdateMainTargetCompositionException(
        UpdateMainTargetCompositionFailure.invalidAction,
      );
    } on InitialSetupException {
      throw const UpdateMainTargetCompositionException(
        UpdateMainTargetCompositionFailure.invalidAction,
      );
    }
    if (!acknowledgeOverlap) {
      for (final Section section in composed.sections) {
        final ActionScheduleWarning? warning = scheduleWarning(
          mainTargetId: composed.id,
          actionId: section.action.id,
          startOn: section.action.anchorOn,
          proposed: section.action.definition,
          targets: all,
        );
        if (warning != null) {
          return UpdateMainTargetCompositionResult(
            saved: false,
            overlap: warning,
          );
        }
      }
    }
    await _freeze(_sessions, current.userId, outcomes);
    await _targets.save(composed);
    return const UpdateMainTargetCompositionResult(saved: true);
  }

  Future<MainTarget> _require(int mainTargetId) async {
    final MainTarget? target = await _targets.findById(mainTargetId);
    if (target == null) {
      throw const UpdateMainTargetCompositionException(
        UpdateMainTargetCompositionFailure.missing,
      );
    }
    return target;
  }
}

void _requireIdentities(
  MainTarget target,
  SetupMainTargetDraft draft,
  Map<int, Section> byAction,
) {
  final Set<int> subTargetIds = <int>{
    for (final SubTarget subTarget in target.subTargets) subTarget.id,
  };
  final Set<int> seenSubTargets = <int>{};
  for (final SetupSubTargetDraft subTarget in draft.subTargets) {
    final int? id = subTarget.id;
    if (id == null) {
      continue;
    }
    if (!subTargetIds.contains(id) || !seenSubTargets.add(id)) {
      throw const UpdateMainTargetCompositionException(
        UpdateMainTargetCompositionFailure.missing,
      );
    }
  }
  final Set<int> seenActions = <int>{};
  for (final SetupActionDraft action in draft.actions) {
    final int? id = action.actionId;
    if (id == null) {
      continue;
    }
    if (!byAction.containsKey(id) || !seenActions.add(id)) {
      throw const UpdateMainTargetCompositionException(
        UpdateMainTargetCompositionFailure.missing,
      );
    }
  }
}

/// 開始日が元のままなら予定を動かさない。
///
/// 進行中の区間では、変えた日を次回の予定日として渡す。未実施では新しい開始日にする。
/// どちらも、途中変更のルールが日付の意味を決める。
CalendarDate? _startChange(Section section, SetupActionDraft draft) {
  if (draft.startOn == section.action.startOn) {
    return null;
  }
  return draft.startOn;
}

UpdateMainTargetCompositionFailure _failureFor(
  RevisionPhase phase,
  DomainInvariantException error,
) {
  if (phase == RevisionPhase.closed) {
    return UpdateMainTargetCompositionFailure.stageClosed;
  }
  final String message = error.message;
  if (message.contains('開始日') || message.contains('予定日')) {
    return UpdateMainTargetCompositionFailure.pastDate;
  }
  return UpdateMainTargetCompositionFailure.invalidAction;
}

ActionDefinition _definitionOf(SetupActionDraft draft) {
  if (draft.goalConsecutiveCount < 1) {
    throw const UpdateMainTargetCompositionException(
      UpdateMainTargetCompositionFailure.invalidAction,
    );
  }
  try {
    return definitionFromSetupDraft(draft);
  } on InitialSetupException {
    throw const UpdateMainTargetCompositionException(
      UpdateMainTargetCompositionFailure.invalidAction,
    );
  } on DomainInvariantException {
    throw const UpdateMainTargetCompositionException(
      UpdateMainTargetCompositionFailure.invalidAction,
    );
  }
}

MainTarget _compose({
  required MainTarget current,
  required SetupMainTargetDraft draft,
  required _IdSource ids,
  required Map<int, int> previousReminderIds,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final Map<int, Section> revisedByAction = <int, Section>{
    for (final Section section in current.sections) section.action.id: section,
  };
  final List<SubTarget> subTargets = <SubTarget>[
    for (final SetupSubTargetDraft subTarget in draft.subTargets)
      SubTarget(
        id: subTarget.id ?? ids.next(),
        vision: _optional(subTarget.vision),
        goalConsecutiveCount: subTarget.goalConsecutiveCount,
      ),
  ];
  final List<Section> sections = <Section>[];
  for (var index = 0; index < draft.actions.length; index++) {
    final SetupActionDraft actionDraft = draft.actions[index];
    final bool isFinal = index == subTargets.length;
    final Section? existing = actionDraft.actionId == null
        ? null
        : revisedByAction[actionDraft.actionId!];
    final Action action = existing == null
        ? Action(
            id: ids.next(),
            startOn: actionDraft.startOn,
            definition: _definitionOf(actionDraft),
          )
        : existing.action;
    final int sectionId = existing?.id ?? ids.next();
    final TargetStatus status = existing?.status ?? TargetStatus.incomplete;
    final int relief = existing?.lowestStageReliefCount ?? 0;
    sections.add(
      isFinal
          ? Section.towardMainTarget(
              id: sectionId,
              stage: Stage(value: index + 1),
              goalConsecutiveCount: actionDraft.goalConsecutiveCount,
              action: action,
              consecutiveCount: existing?.consecutiveCount,
              accumulatedMissCount: existing?.accumulatedMissCount,
              allowedMissCount: existing?.allowedMissCount,
              lowestStageReliefCount: relief,
              destinationAchieved: existing?.destinationAchieved ?? false,
              overdueFoldedThrough: existing?.overdueFoldedThrough,
              status: status,
            )
          : Section.towardSubTarget(
              id: sectionId,
              stage: Stage(value: index + 1),
              destinationSubTargetId: subTargets[index].id,
              action: action,
              consecutiveCount: existing?.consecutiveCount,
              accumulatedMissCount: existing?.accumulatedMissCount,
              allowedMissCount: existing?.allowedMissCount,
              lowestStageReliefCount: relief,
              destinationAchieved: existing?.destinationAchieved ?? false,
              overdueFoldedThrough: existing?.overdueFoldedThrough,
              status: status,
            ),
    );
  }
  final MainTarget shaped = current.copyWith(
    vision: draft.vision.trim(),
    subTargets: subTargets,
    sections: _promoteProgress(sections),
  );
  return _withReminders(
    shaped,
    ids: ids,
    previousReminderIds: previousReminderIds,
    nowUtc: nowUtc,
    utcOffset: utcOffset,
  );
}

List<Section> _promoteProgress(List<Section> sections) {
  var inProgress = 0;
  for (final Section section in sections) {
    if (section.status == TargetStatus.inProgress) {
      inProgress += 1;
    }
  }
  if (inProgress == 1) {
    return sections;
  }
  if (inProgress > 1) {
    final List<Section> demoted = <Section>[];
    var kept = false;
    for (final Section section in sections) {
      if (section.status != TargetStatus.inProgress) {
        demoted.add(section);
        continue;
      }
      if (!kept) {
        demoted.add(section);
        kept = true;
        continue;
      }
      demoted.add(section.copyWith(status: TargetStatus.incomplete));
    }
    return demoted;
  }
  for (final Section section in sections) {
    if (section.status != TargetStatus.incomplete) {
      continue;
    }
    return <Section>[
      for (final Section item in sections)
        if (item.id == section.id)
          item.copyWith(status: TargetStatus.inProgress)
        else
          item,
    ];
  }
  return sections;
}

MainTarget _withReminders(
  MainTarget target, {
  required _IdSource ids,
  required Map<int, int> previousReminderIds,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final CurrentState state = const AchievementCalculator().currentStateOf(
    target,
  );
  const ReminderPlanner planner = ReminderPlanner();
  return target.copyWith(
    sections: <Section>[
      for (final Section section in target.sections)
        _withReminder(
          section: section,
          planner: planner,
          state: state,
          ids: ids,
          previousReminderIds: previousReminderIds,
          nowUtc: nowUtc,
          utcOffset: utcOffset,
        ),
    ],
  );
}

Section _withReminder({
  required Section section,
  required ReminderPlanner planner,
  required CurrentState state,
  required _IdSource ids,
  required Map<int, int> previousReminderIds,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  if (!section.action.definition.notificationEnabled ||
      section.status == TargetStatus.completed) {
    return section;
  }
  final ReminderNotification reminder = planner.plan(
    id: previousReminderIds[section.action.id] ?? ids.next(),
    action: section.action,
    state: state,
    nowUtc: nowUtc,
    utcOffset: utcOffset,
  );
  return section.copyWith(action: section.action.copyWith(reminder: reminder));
}

Future<void> _freeze(
  ScheduledSessionRepository sessions,
  int userId,
  List<ActionRevisionOutcome> outcomes,
) async {
  final bool anyFrozen = outcomes.any(
    (ActionRevisionOutcome outcome) => outcome.frozenDates.isNotEmpty,
  );
  if (!anyFrozen) {
    return;
  }
  final List<ScheduledSession> owned = await sessions.findByUserId(userId);
  var maxId = 0;
  final Map<int, Set<CalendarDate>> recorded = <int, Set<CalendarDate>>{};
  for (final ScheduledSession session in owned) {
    if (session.id > maxId) {
      maxId = session.id;
    }
    final int? sectionId = session.sectionId;
    if (sectionId == null) {
      continue;
    }
    recorded
        .putIfAbsent(sectionId, () => <CalendarDate>{})
        .add(session.executedOn);
  }
  for (final ActionRevisionOutcome outcome in outcomes) {
    final Set<CalendarDate> dates = recorded.putIfAbsent(
      outcome.sectionId,
      () => <CalendarDate>{},
    );
    for (final CalendarDate date in outcome.frozenDates) {
      if (!dates.add(date)) {
        continue;
      }
      maxId += 1;
      await sessions.save(
        const SessionRules().project(
          id: maxId,
          userId: userId,
          sectionId: outcome.sectionId,
          actionId: _actionIdOf(outcome),
          definition: outcome.previousDefinition,
          executedOn: date,
        ),
      );
    }
  }
}

int _actionIdOf(ActionRevisionOutcome outcome) {
  for (final Section section in outcome.mainTarget.sections) {
    if (section.id == outcome.sectionId) {
      return section.action.id;
    }
  }
  throw DomainInvariantException('固定する区間が見つかりません。');
}

String? _optional(String? value) {
  if (value == null) {
    return null;
  }
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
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

Section _sectionByAction(MainTarget target, int actionId) {
  for (final Section section in target.sections) {
    if (section.action.id == actionId) {
      return section;
    }
  }
  throw const UpdateMainTargetCompositionException(
    UpdateMainTargetCompositionFailure.missing,
  );
}

final class _IdSource {
  _IdSource(this._next);

  int _next;

  int next() {
    final int id = _next;
    _next += 1;
    return id;
  }
}
