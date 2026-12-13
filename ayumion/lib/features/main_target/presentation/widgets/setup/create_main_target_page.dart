import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/complete_initial_setup.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/application/update_main_target_composition.dart';
import 'package:ayumion/features/scheduled_session/application/action_board.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/presentation/widgets/action_plan/action_plan_connector.dart';
import 'package:ayumion/features/main_target/presentation/widgets/action_plan/action_plan_step_card.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/create_action_form.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_dashed_button.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_fields.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_flow.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/schedule_math.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// メインターゲット1件を、目指す姿と区間のアクションを同じ画面で作る。
///
/// [mainTargetId] があるときは、その保存済み目標を入力した状態で開く。
class CreateMainTargetPage extends HookConsumerWidget {
  const CreateMainTargetPage({this.mainTargetId, super.key});

  final int? mainTargetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<HomeSnapshot> snapshot = ref.watch(homeSnapshotProvider);
    final ObjectRef<MainTarget?> held = useRef<MainTarget?>(null);
    final ObjectRef<bool> resolved = useRef<bool>(mainTargetId == null);
    if (mainTargetId != null &&
        !resolved.value &&
        (snapshot.hasValue || snapshot.hasError)) {
      held.value = snapshot.hasValue
          ? _targetById(snapshot.requireValue.targets, mainTargetId!)
          : null;
      resolved.value = true;
    }
    if (!resolved.value) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (mainTargetId != null && held.value == null) {
      final AppLocalizations l10n = AppLocalizations.of(context);
      return Scaffold(
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: context.canPop() ? () => context.pop() : null,
                icon: const BackButtonIcon(),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.all(16),
                child: Text(l10n.homeEditFailed),
              ),
            ],
          ),
        ),
      );
    }
    return _CreateMainTargetForm(source: held.value);
  }
}

class _CreateMainTargetForm extends HookConsumerWidget {
  const _CreateMainTargetForm({this.source});

  final MainTarget? source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final SetupFlow flow = useMemoized(
      () => source == null
          ? SetupFlow(now: ref.read(wallClockProvider)())
          : SetupFlow.editing(source!, now: ref.read(wallClockProvider)()),
    );
    // useState の初期値は毎回評価される。段が増えたあとに single を呼ぶと壊れる。
    final ObjectRef<Set<ActionEditor>?> opened = useRef(null);
    if (opened.value == null) {
      opened.value = source == null
          ? <ActionEditor>{flow.actions.single}
          : Set<ActionEditor>.of(flow.actions);
    }
    final ValueNotifier<Set<ActionEditor>> expanded = useState(opened.value!);
    final ValueNotifier<int> revision = useState(0);
    final ValueNotifier<bool> showErrors = useState(false);
    final ValueNotifier<bool> saving = useState(false);
    final ValueNotifier<InitialSetupFailure?> saveFailure = useState(null);
    final ValueNotifier<String?> editFailure = useState<String?>(null);
    final TextEditingController vision = useBoundController(
      flow.vision,
      (String value) => flow.vision = value,
    );
    final HomeSnapshot? snapshot = ref
        .watch(homeSnapshotProvider)
        .asData
        ?.value;
    final List<MainTarget> saved = snapshot?.targets ?? const <MainTarget>[];
    flow.replaceExternal(externalSchedulesOf(saved, exceptId: source?.id));

    void refresh() {
      for (var index = 0; index < flow.actions.length; index++) {
        if (expanded.value.contains(flow.actions[index])) {
          flow.lockStartDate(index);
        }
      }
      revision.value += 1;
    }

    void edited({int? fromStage}) {
      saveFailure.value = null;
      editFailure.value = null;
      if (source == null) {
        flow.recalculateLaterStartDates(fromIndex: fromStage ?? 1);
      }
      refresh();
    }

    void toggle(ActionEditor editor) {
      final Set<ActionEditor> next = <ActionEditor>{...expanded.value};
      if (!next.add(editor)) {
        next.remove(editor);
      } else {
        flow.lockStartDate(flow.actions.indexOf(editor));
      }
      expanded.value = next;
      revision.value += 1;
    }

    Future<void> finish() async {
      if (saving.value) {
        return;
      }
      final int? invalid = flow.firstInvalidSection();
      if (flow.vision.trim().isEmpty || invalid != null) {
        showErrors.value = true;
        if (invalid != null) {
          expanded.value = <ActionEditor>{
            ...expanded.value,
            flow.actions[invalid],
          };
          flow.lockStartDate(invalid);
        }
        refresh();
        return;
      }
      if (source == null) {
        flow.recalculateLaterStartDates();
      }
      flow.lockPendingStartDates();
      if (flow.hasUnacceptedOverlap) {
        showErrors.value = true;
        final Set<ActionEditor> next = <ActionEditor>{...expanded.value};
        for (var index = 0; index < flow.actions.length; index++) {
          if (flow.overlapAt(index) != null) {
            next.add(flow.actions[index]);
          }
        }
        expanded.value = next;
        refresh();
        return;
      }
      final draft = flow.toDraft();
      if (draft == null) {
        showErrors.value = true;
        refresh();
        return;
      }
      saving.value = true;
      editFailure.value = null;
      final DateTime now = ref.read(wallClockProvider)();
      final MainTarget? editing = source;
      try {
        if (editing == null) {
          await ref
              .read(completeInitialSetupProvider)
              .execute(
                drafts: <SetupMainTargetDraft>[draft],
                nowUtc: now.toUtc(),
                utcOffset: now.timeZoneOffset,
              );
        } else {
          final bool saved = await _saveEdit(
            context: context,
            ref: ref,
            l10n: l10n,
            targetId: editing.id,
            draft: draft,
            now: now,
            acknowledgeOverlap: flow.hasAcceptedOverlap,
            report: (String message) => editFailure.value = message,
          );
          if (!saved) {
            saving.value = false;
            refresh();
            return;
          }
        }
        ref.invalidate(homeSnapshotProvider);
        if (!context.mounted) {
          return;
        }
        context.go('/home');
      } on InitialSetupException catch (error) {
        saveFailure.value = error.failure;
        saving.value = false;
        showErrors.value = true;
        refresh();
      } on UpdateMainTargetCompositionException catch (error) {
        editFailure.value = _editFailureMessage(l10n, error.failure);
        saving.value = false;
        showErrors.value = true;
        refresh();
      }
    }

    final bool visionMissing = showErrors.value && flow.vision.trim().isEmpty;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ButtonStyle buttonStyle = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );

    return Scaffold(
      key: const ValueKey<String>('create-main-target-page'),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 24),
          children: <Widget>[
            _Header(onBack: context.canPop() ? () => context.pop() : null),
            const SizedBox(height: 16),
            Text(
              l10n.setupMainHeading,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            SetupTextField(
              fieldKey: const ValueKey<String>('vision-0'),
              controller: vision,
              hint: l10n.setupVisionHint,
              error: visionMissing ? l10n.setupVisionRequired : null,
              onChanged: (_) => edited(),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.setupVisionExample,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            for (
              var index = 0;
              index < flow.subTargets.length;
              index++
            ) ...<Widget>[
              _ActionCard(
                flow: flow,
                index: index,
                editor: flow.actions[index],
                subTarget: flow.subTargets[index],
                expanded: expanded.value.contains(flow.actions[index]),
                showErrors: showErrors.value,
                onToggle: () => toggle(flow.actions[index]),
                onEdited: () => edited(fromStage: index),
                canEditStartDate: source != null || index == 0,
                onDelete: () {
                  final ActionEditor removed = flow.actions[index];
                  flow.removeSubTarget(index);
                  expanded.value = <ActionEditor>{
                    for (final ActionEditor editor in expanded.value)
                      if (!identical(editor, removed)) editor,
                  };
                  if (source == null) {
                    flow.recalculateLaterStartDates(fromIndex: index);
                  }
                  refresh();
                },
              ),
              const ActionPlanConnector(),
            ],
            SetupDashedButton(
              buttonKey: const ValueKey<String>('setup-add-sub-target'),
              label: l10n.actionPlanAddSubTarget,
              onPressed: () {
                final ActionEditor created = flow.addSubTarget();
                expanded.value = <ActionEditor>{...expanded.value, created};
                if (source == null) {
                  flow.recalculateLaterStartDates(
                    fromIndex: flow.actions.indexOf(created),
                  );
                }
                refresh();
              },
            ),
            const ActionPlanConnector(),
            _ActionCard(
              flow: flow,
              index: flow.actions.length - 1,
              editor: flow.actions.last,
              expanded: expanded.value.contains(flow.actions.last),
              showErrors: showErrors.value,
              onToggle: () => toggle(flow.actions.last),
              onEdited: () => edited(fromStage: flow.actions.length - 1),
              canEditStartDate: source != null || flow.actions.length == 1,
            ),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceContainerLowest,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            key: ValueKey<int>(revision.value),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (editFailure.value != null || saveFailure.value != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 8),
                    child: Text(editFailure.value ?? l10n.setupSaveFailed),
                  ),
                FilledButton(
                  key: const ValueKey<String>('setup-primary'),
                  style: buttonStyle,
                  onPressed: saving.value ? null : finish,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          source == null
                              ? l10n.actionPlanFinish
                              : l10n.homeEditSave,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.arrow_forward,
                        size: 18,
                        textDirection: Directionality.of(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

MainTarget? _targetById(List<MainTarget> targets, int id) {
  for (final MainTarget target in targets) {
    if (target.id == id) {
      return target;
    }
  }
  return null;
}

Future<bool> _saveEdit({
  required BuildContext context,
  required WidgetRef ref,
  required AppLocalizations l10n,
  required int targetId,
  required SetupMainTargetDraft draft,
  required DateTime now,
  required bool acknowledgeOverlap,
  required void Function(String message) report,
}) async {
  var confirmGoal = false;
  while (context.mounted) {
    final UpdateMainTargetCompositionResult result = await ref
        .read(updateMainTargetCompositionProvider)
        .execute(
          mainTargetId: targetId,
          draft: draft,
          nowUtc: now.toUtc(),
          utcOffset: now.timeZoneOffset,
          acknowledgeOverlap: acknowledgeOverlap,
          confirmGoalReached: confirmGoal,
        );
    if (result.goalConfirmationRequired && !confirmGoal) {
      if (!context.mounted) {
        return false;
      }
      final bool confirmed = await _confirmGoalReached(
        context,
        towardMain: result.goalOnFinal,
      );
      if (!confirmed) {
        return false;
      }
      confirmGoal = true;
      continue;
    }
    if (result.overlap != null) {
      final ActionScheduleWarning warning = result.overlap!;
      final String otherName = warning.otherName.trim().isEmpty
          ? l10n.setupUnnamedSubTarget
          : warning.otherName.trim();
      report(
        l10n.setupOverlapBody(
          otherName,
          formatClock(warning.otherStart),
          formatClock(warning.otherEnd),
        ),
      );
      return false;
    }
    return result.saved;
  }
  return false;
}

String _editFailureMessage(
  AppLocalizations l10n,
  UpdateMainTargetCompositionFailure failure,
) {
  switch (failure) {
    case UpdateMainTargetCompositionFailure.emptyVision:
      return l10n.setupVisionRequired;
    case UpdateMainTargetCompositionFailure.missing:
      return l10n.homeEditFailed;
    case UpdateMainTargetCompositionFailure.invalidAction:
      return l10n.setupSaveFailed;
    case UpdateMainTargetCompositionFailure.stageClosed:
      return l10n.homeEditStageClosed;
    case UpdateMainTargetCompositionFailure.pastDate:
      return l10n.setupDateBeforeToday;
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

/// 保存済みメインターゲットの、時刻指定アクション。同じターゲット内は含めない。
List<ExternalTimedAction> externalSchedulesOf(
  List<MainTarget> targets, {
  int? exceptId,
}) {
  final List<ExternalTimedAction> external = <ExternalTimedAction>[];
  for (final MainTarget target in targets) {
    if (target.id == exceptId) {
      continue;
    }
    for (final section in target.sections) {
      final TimedSchedule? schedule = timedScheduleOf(
        actionId: section.action.id,
        startOn: section.action.anchorOn,
        definition: section.action.definition,
      );
      if (schedule == null) {
        continue;
      }
      final String content = section.action.definition.content.trim();
      external.add(
        ExternalTimedAction(
          name: content.isEmpty ? target.vision : content,
          schedule: schedule,
        ),
      );
    }
  }
  return external;
}

class _Header extends StatelessWidget {
  const _Header({required this.onBack});

  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: onBack,
          icon: const BackButtonIcon(),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.actionPlanTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.actionPlanSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.flow,
    required this.index,
    required this.editor,
    required this.expanded,
    required this.showErrors,
    required this.onToggle,
    required this.onEdited,
    required this.canEditStartDate,
    this.subTarget,
    this.onDelete,
  });

  final SetupFlow flow;
  final int index;
  final ActionEditor editor;
  final SubTargetEditor? subTarget;
  final bool expanded;
  final bool showErrors;
  final VoidCallback onToggle;
  final VoidCallback onEdited;
  final bool canEditStartDate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final bool finalStep = subTarget == null;
    final Color accent = finalStep ? colors.secondary : colors.primary;
    final bool filled = editor.content.trim().isNotEmpty;
    final String status = expanded
        ? l10n.actionPlanStatusEditing
        : filled
        ? l10n.actionPlanStatusDone
        : l10n.actionPlanStatusEditing;

    return ActionPlanStepCard(
      key: ValueKey<ActionEditor>(editor),
      ribbon: finalStep
          ? ActionPlanRibbon(label: l10n.actionPlanFinalBadge, color: accent)
          : null,
      leading: finalStep
          ? CircleAvatar(
              radius: 18,
              backgroundColor: accent.withValues(alpha: 0.18),
              child: Icon(Icons.track_changes, color: accent),
            )
          : ActionPlanStepBadge(
              number: index + 1,
              accent: accent,
              filled: expanded,
            ),
      eyebrow: finalStep
          ? Text(
              l10n.actionPlanFinalEyebrow,
              style: theme.textTheme.labelMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            )
          : Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  l10n.actionPlanStepLabel(index + 1),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                ActionPlanStatusChip(
                  label: status,
                  color: expanded ? accent : colors.onSurfaceVariant,
                ),
              ],
            ),
      heading: finalStep
          ? l10n.actionPlanFinalHeading
          : l10n.actionPlanSubTargetHeading,
      subtitle: finalStep
          ? l10n.actionPlanFinalIntro
          : l10n.actionPlanEditingIntro,
      accent: accent,
      expanded: expanded,
      onToggle: onToggle,
      onDelete: onDelete,
      deleteTooltip: l10n.actionPlanDeleteSubTarget,
      deleteKey: subTarget == null
          ? null
          : ValueKey<String>('setup-delete-sub-${subTarget!.id}'),
      background: finalStep
          ? Color.alphaBlend(
              accent.withValues(alpha: 0.08),
              colors.surfaceContainerLowest,
            )
          : null,
      borderColor: expanded || finalStep ? accent : null,
      borderWidth: expanded || finalStep ? 1.5 : 1,
      summary: _Summary(editor: editor),
      body: CreateActionForm(
        key: ValueKey<String>('action-form-$index'),
        editor: editor,
        sectionIndex: index,
        subTarget: subTarget,
        contentLabel: finalStep
            ? l10n.actionPlanFinalActionLabel
            : l10n.actionPlanActionContentLabel,
        isFirstStage: index == 0,
        startDateEditable: canEditStartDate,
        issues: flow.issuesFor(index),
        showErrors: showErrors,
        overlap: flow.overlapAt(index),
        onEdited: onEdited,
        onStartDateTouched: () => flow.touchStartDate(index),
        onCandidate: (_) => onEdited(),
        onKeepOverlap: () {
          flow.acceptOverlap(index);
          onEdited();
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.editor});

  final ActionEditor editor;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool timed = editor.kind == SetupConditionKind.time;
    final String content = editor.content.trim();
    final int? interval = parseAtLeast(editor.intervalText, 1);
    final int? goal = parseAtLeast(editor.goalText, 1);
    final String when = timed
        ? '${editor.startTimeText}–${editor.endTimeText}'
        : editor.startText.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          content.isEmpty ? l10n.setupContentHint : content,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: content.isEmpty ? theme.colorScheme.onSurfaceVariant : null,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            if (when.isNotEmpty)
              ActionPlanSummaryChip(label: when, icon: Icons.schedule),
            if (editor.place.trim().isNotEmpty)
              ActionPlanSummaryChip(
                label: editor.place.trim(),
                icon: Icons.place_outlined,
              ),
            if (interval != null)
              ActionPlanSummaryChip(
                label: l10n.setupIntervalEvery(interval),
                icon: Icons.repeat,
              ),
            if (goal != null)
              ActionPlanSummaryChip(
                label: l10n.setupGoalCount(goal),
                icon: Icons.bolt,
              ),
          ],
        ),
      ],
    );
  }
}
