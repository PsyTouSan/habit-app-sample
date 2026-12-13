import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/domain/models/action.dart'
    as domain;
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/models/sub_target.dart';
import 'package:ayumion/features/main_target/domain/services/action_revision_policy.dart';
import 'package:ayumion/features/main_target/domain/services/section_layout.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/action_editor_form.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_flow.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_target_menu.dart';
import 'package:ayumion/features/scheduled_session/application/action_board.dart';
import 'package:ayumion/features/scheduled_session/application/revise_action.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/action_definition.dart';
import 'package:ayumion/shared/domain/action_interval.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/completion_condition.dart';
import 'package:ayumion/shared/domain/condition_form.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:ayumion/shared/domain/remind_lead_time.dart';
import 'package:ayumion/shared/domain/start_condition.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 既存のアクションを、初回セットアップと同じ入力で更新する。
///
/// `/setup` の新規作成とは別で、初回セットアップの完了処理は呼ばない。
class ActionDefinitionEditPage extends ConsumerWidget {
  const ActionDefinitionEditPage({
    required this.mainTargetId,
    required this.actionId,
    super.key,
  });

  final int mainTargetId;
  final int actionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<HomeSnapshot> snapshot = ref.watch(homeSnapshotProvider);
    return snapshot.when(
      data: (HomeSnapshot data) {
        final _Editable? editable = _find(data);
        if (editable == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.actionEditTitle)),
            body: Center(child: Text(l10n.detailMissing)),
          );
        }
        final Object? extra = GoRouterState.of(context).extra;
        return _ActionSetupEditForm(
          editable: editable,
          targets: data.targets,
          draft: extra is ActionDefinition ? extra : null,
        );
      },
      error: (_, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.actionEditTitle)),
        body: Center(
          child: TextButton(
            onPressed: () => ref.invalidate(homeSnapshotProvider),
            child: Text(l10n.setupRetry),
          ),
        ),
      ),
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.actionEditTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  _Editable? _find(HomeSnapshot data) {
    for (final MainTarget target in data.targets) {
      if (target.id != mainTargetId) {
        continue;
      }
      for (final Section section in target.sections) {
        if (section.action.id == actionId) {
          return _Editable.of(
            target: target,
            section: section,
            sessions: data.sessions,
            today: data.today,
          );
        }
      }
    }
    return null;
  }
}

/// 編集するアクションと、区間の状態から決まる入力の制約。
final class _Editable {
  const _Editable({
    required this.target,
    required this.section,
    required this.phase,
    required this.today,
    required this.shownDate,
    required this.goal,
    required this.minimumGoal,
  });

  factory _Editable.of({
    required MainTarget target,
    required Section section,
    required List<ScheduledSession> sessions,
    required CalendarDate today,
  }) {
    const ActionRevisionPolicy policy = ActionRevisionPolicy();
    final RevisionPhase phase = policy.phaseOf(section, today: today);
    final domain.Action action = section.action;
    // 進行中の区間では、開始日の欄に次回の予定日を出し、変えると再開日になる。
    final CalendarDate shownDate = phase == RevisionPhase.running
        ? nextOpenDate(
            startOn: action.anchorOn,
            interval: action.definition.interval,
            sectionId: section.id,
            sessions: sessions,
            from: today,
          )
        : action.startOn;
    return _Editable(
      target: target,
      section: section,
      phase: phase,
      today: today,
      shownDate: shownDate,
      goal: goalConsecutiveCountOf(target, section),
      minimumGoal: policy.minimumGoalOf(section, today: today),
    );
  }

  final MainTarget target;
  final Section section;
  final RevisionPhase phase;
  final CalendarDate today;

  /// 開始日の欄に最初に出す日。
  final CalendarDate shownDate;
  final int goal;
  final int minimumGoal;

  bool get closed => phase == RevisionPhase.closed;

  ActionIssues issuesOf(ActionEditor editor) {
    if (closed) {
      return analyzeAction(editor, goalText: editor.goalText);
    }
    return analyzeAction(
      editor,
      goalText: editor.goalText,
      earliestDate: today,
      keptDate: shownDate,
      minimumGoal: minimumGoal,
      keptGoal: goal,
    );
  }

  /// 入力した日付が最初に出した日と違うときだけ、その日を返す。
  CalendarDate? changedDate(ActionEditor editor) {
    final CalendarDate? date = parseDate(editor.startDateText);
    return date == null || date == shownDate ? null : date;
  }

  /// 「後続もずらす」でずらす日数。スイッチを出さないなら null。
  int? shiftDays(ActionEditor editor) {
    if (phase != RevisionPhase.notStarted) {
      return null;
    }
    final ActionDefinition? definition = _definitionFrom(editor);
    final int? goalCount = parseAtLeast(editor.goalText, 1);
    if (definition == null || goalCount == null) {
      return null;
    }
    final int? days = const ActionRevisionPolicy().followingShiftDays(
      target,
      actionId: section.action.id,
      revision: ActionRevision(
        definition: definition,
        goalConsecutiveCount: goalCount,
        startOn: changedDate(editor),
      ),
      today: today,
    );
    return days == 0 ? null : days;
  }
}

class _ActionSetupEditForm extends HookConsumerWidget {
  const _ActionSetupEditForm({
    required this.editable,
    required this.targets,
    this.draft,
  });

  final _Editable editable;
  final List<MainTarget> targets;
  final ActionDefinition? draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Section section = editable.section;
    final ActionEditor editor = useMemoized(
      () => _editorFrom(
        section.action,
        editable.goal,
        startOn: editable.shownDate,
        draft: draft,
      ),
    );
    final ValueNotifier<int> revision = useState(0);
    final ValueNotifier<bool> showErrors = useState(false);
    final ValueNotifier<bool> busy = useState(false);
    final ValueNotifier<String?> failure = useState<String?>(null);
    final ValueNotifier<String?> accepted = useState<String?>(null);
    final ValueNotifier<ActionScheduleWarning?> reported =
        useState<ActionScheduleWarning?>(null);
    final ValueNotifier<bool> shiftFollowing = useState(false);
    final String signature = _overlapSignature(editor);
    final bool acknowledged = accepted.value == signature;
    final ActionOverlapNotice? overlap = acknowledged || editable.closed
        ? null
        : _overlapNotice(
                target: editable.target,
                section: section,
                editor: editor,
                targets: targets,
              ) ??
              _noticeOf(reported.value);
    final int? shiftDays = editable.shiftDays(editor);

    void refresh() => revision.value += 1;

    void edited() {
      failure.value = null;
      reported.value = null;
      refresh();
    }

    Future<void> save({required bool acknowledged}) => _save(
      context,
      ref,
      editor: editor,
      showErrors: showErrors,
      busy: busy,
      failure: failure,
      accepted: accepted,
      reported: reported,
      shiftFollowing: shiftFollowing.value && shiftDays != null,
      acknowledged: acknowledged,
    );

    final bool towardMain = section.isFinal;
    final String selected = _destinationLabel(l10n, editable.target, section);
    final TextTheme text = Theme.of(context).textTheme;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.actionEditTitle)),
      body: Column(
        children: <Widget>[
          if (editable.closed)
            Padding(
              key: const ValueKey<String>('action-closed-notice'),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
              child: Text(
                l10n.actionClosedNotice,
                style: text.bodyMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          Expanded(
            child: ActionEditorForm(
              editor: editor,
              menuLabel: towardMain
                  ? l10n.setupSelectedMainTarget
                  : l10n.setupSelectedSubTarget,
              selectedTarget: selected,
              // 段1だけ開始日、それ以降は開始日（予定）。
              isInitialTarget: section.stage.value == 1,
              showTargetMenu: false,
              readOnly: editable.closed,
              dateLabel: editable.phase == RevisionPhase.running
                  ? l10n.setupNextScheduledDateLabel
                  : null,
              firstDate: editable.closed ? null : editable.today,
              targets: <SetupTargetOption>[SetupTargetOption(selected)],
              onSelectTarget: (_) {},
              goalText: editor.goalText,
              issues: editable.issuesOf(editor),
              showErrors: showErrors.value,
              overlap: overlap,
              onGoalChanged: (String value) => editor.goalText = value,
              onEdited: edited,
              onCandidate: (_) => edited(),
              onKeepOverlap: busy.value
                  ? () {}
                  : () => save(acknowledged: true),
            ),
          ),
          if (shiftDays != null)
            SwitchListTile(
              key: const ValueKey<String>('action-shift-following'),
              title: Text(l10n.actionShiftFollowing),
              subtitle: Text(
                shiftDays > 0
                    ? l10n.actionShiftFollowingLater(shiftDays)
                    : l10n.actionShiftFollowingEarlier(-shiftDays),
              ),
              value: shiftFollowing.value,
              onChanged: (bool value) => shiftFollowing.value = value,
            ),
          if (failure.value != null)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
              child: Text(
                failure.value!,
                style: text.bodyMedium?.copyWith(color: colors.error),
              ),
            ),
          if (!editable.closed)
            SafeArea(
              top: false,
              child: Padding(
                key: ValueKey<int>(revision.value),
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey<String>('action-save'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: !editable.closed ? colors.primary : null,
                    ),
                    onPressed: busy.value
                        ? null
                        : () => save(acknowledged: false),
                    child: Text(l10n.actionSave),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    WidgetRef ref, {
    required ActionEditor editor,
    required ValueNotifier<bool> showErrors,
    required ValueNotifier<bool> busy,
    required ValueNotifier<String?> failure,
    required ValueNotifier<String?> accepted,
    required ValueNotifier<ActionScheduleWarning?> reported,
    required bool shiftFollowing,
    required bool acknowledged,
  }) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (editable.issuesOf(editor).hasAny) {
      showErrors.value = true;
      return;
    }
    final String signature = _overlapSignature(editor);
    final ActionOverlapNotice? overlap = _overlapNotice(
      target: editable.target,
      section: editable.section,
      editor: editor,
      targets: targets,
    );
    if (overlap != null && accepted.value != signature && !acknowledged) {
      return;
    }
    if (acknowledged) {
      accepted.value = signature;
    }
    final ActionDefinition? definition = _definitionFrom(editor);
    final int? goal = parseAtLeast(editor.goalText, 1);
    if (definition == null || goal == null) {
      showErrors.value = true;
      return;
    }
    busy.value = true;
    failure.value = null;
    try {
      Future<ReplaceDefinitionResult> submit({required bool confirm}) {
        final DateTime now = ref.read(wallClockProvider)();
        return ref
            .read(executeSessionProvider)
            .replaceDefinition(
              mainTargetId: editable.target.id,
              actionId: editable.section.action.id,
              definition: definition,
              goalConsecutiveCount: goal,
              startOn: editable.changedDate(editor),
              nowUtc: now.toUtc(),
              utcOffset: now.timeZoneOffset,
              confirmGoalReached: confirm,
              shiftFollowing: shiftFollowing,
              acknowledgeOverlap: accepted.value == signature,
            );
      }

      ReplaceDefinitionResult result = await submit(confirm: false);
      if (result.goalConfirmationRequired) {
        if (!context.mounted) {
          return;
        }
        final bool confirmed = await _confirmGoalReached(
          context,
          towardMain: editable.section.isFinal,
        );
        if (!confirmed) {
          return;
        }
        result = await submit(confirm: true);
      }
      if (!result.saved) {
        reported.value = result.overlap;
        return;
      }
      ref.invalidate(homeSnapshotProvider);
      if (context.mounted) {
        context.pop();
      }
    } on ReviseActionException catch (error) {
      if (context.mounted) {
        failure.value = error.failure == ReviseActionFailure.sectionClosed
            ? l10n.actionClosedNotice
            : l10n.actionCommandFailed;
      }
    } catch (_) {
      if (context.mounted) {
        failure.value = l10n.actionCommandFailed;
      }
    } finally {
      if (context.mounted) {
        busy.value = false;
      }
    }
  }
}

Future<bool> _confirmGoalReached(
  BuildContext context, {
  required bool towardMain,
}) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) => AlertDialog(
      key: const ValueKey<String>('action-goal-reached-dialog'),
      title: Text(l10n.actionGoalReachedTitle),
      content: Text(
        towardMain
            ? l10n.actionGoalReachedMainTarget
            : l10n.actionGoalReachedSubTarget,
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey<String>('action-goal-reached-confirm'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.actionGoalReachedConfirm),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

String _destinationLabel(
  AppLocalizations l10n,
  MainTarget target,
  Section section,
) {
  if (section.isFinal) {
    return target.vision;
  }
  for (final SubTarget subTarget in target.subTargets) {
    if (subTarget.id != section.destinationSubTargetId) {
      continue;
    }
    final String? vision = subTarget.vision?.trim();
    if (vision != null && vision.isNotEmpty) {
      return vision;
    }
  }
  return l10n.setupUnnamedSubTarget;
}

ActionEditor _editorFrom(
  domain.Action action,
  int goal, {
  required CalendarDate startOn,
  ActionDefinition? draft,
}) {
  final ActionDefinition definition = draft ?? action.definition;
  final ActionEditor editor = ActionEditor(startOn: startOn);
  editor.content = definition.content;
  editor.place = definition.place ?? '';
  editor.intervalText = '${definition.interval.days}';
  editor.goalText = '$goal';
  editor.reminder = definition.notificationEnabled;
  if (definition.startCondition.form == ConditionForm.textOnly) {
    editor.kind = SetupConditionKind.text;
    editor.startText = definition.startCondition.text ?? '';
    editor.endText = definition.completionCondition.text ?? '';
    final ClockTime? notificationTime = definition.notificationTime;
    if (notificationTime != null) {
      editor.notificationTimeText = formatClock(notificationTime);
    }
    return editor;
  }
  editor.kind = SetupConditionKind.time;
  editor.startTimeText = formatClock(definition.startCondition.time!);
  editor.endTimeText = formatClock(definition.completionCondition.time!);
  editor.leadText = '${definition.remindLeadTime?.minutes ?? 30}';
  return editor;
}

ActionOverlapNotice? _overlapNotice({
  required MainTarget target,
  required Section section,
  required ActionEditor editor,
  required List<MainTarget> targets,
}) {
  final ActionDefinition? proposed = _definitionFrom(editor);
  if (proposed == null) {
    return null;
  }
  return _noticeOf(
    scheduleWarning(
      mainTargetId: target.id,
      actionId: section.action.id,
      startOn: parseDate(editor.startDateText) ?? section.action.anchorOn,
      proposed: proposed,
      targets: targets,
    ),
  );
}

ActionOverlapNotice? _noticeOf(ActionScheduleWarning? warning) {
  if (warning == null) {
    return null;
  }
  return ActionOverlapNotice(
    otherName: warning.otherName,
    otherStart: warning.otherStart,
    otherEnd: warning.otherEnd,
    candidateStarts: warning.candidateStarts,
  );
}

ActionDefinition? _definitionFrom(ActionEditor editor) {
  if (analyzeAction(editor, goalText: editor.goalText).hasAny) {
    return null;
  }
  final String? place = editor.place.trim().isEmpty
      ? null
      : editor.place.trim();
  final int interval = parseAtLeast(editor.intervalText, 1)!;
  try {
    if (editor.kind == SetupConditionKind.time) {
      final int? lead = parseAtLeast(editor.leadText, 0);
      return ActionDefinition(
        startCondition: StartCondition(time: parseClock(editor.startTimeText)),
        completionCondition: CompletionCondition(
          time: parseClock(editor.endTimeText),
        ),
        place: place,
        interval: ActionInterval(days: interval),
        content: editor.content.trim(),
        notificationEnabled: editor.reminder,
        remindLeadTime: editor.reminder ? RemindLeadTime(minutes: lead!) : null,
      );
    }
    return ActionDefinition(
      startCondition: StartCondition(text: editor.startText.trim()),
      completionCondition: CompletionCondition(text: editor.endText.trim()),
      place: place,
      interval: ActionInterval(days: interval),
      content: editor.content.trim(),
      notificationEnabled: editor.reminder,
      notificationTime: editor.reminder
          ? parseClock(editor.notificationTimeText)
          : null,
    );
  } on DomainInvariantException {
    return null;
  }
}

String _overlapSignature(ActionEditor editor) {
  return '${editor.startDateText}|${editor.startTimeText}|'
      '${editor.endTimeText}|${editor.intervalText}';
}
