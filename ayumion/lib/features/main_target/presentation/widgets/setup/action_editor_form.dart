import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_fields.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_flow.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_overlap_notice.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_target_menu.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// 登録済みアクションの編集で使う入力。作成画面のカードとは別にする。
class ActionEditorForm extends HookWidget {
  const ActionEditorForm({
    required this.editor,
    required this.menuLabel,
    required this.selectedTarget,
    required this.isInitialTarget,
    required this.targets,
    required this.onSelectTarget,
    required this.goalText,
    required this.issues,
    required this.showErrors,
    required this.overlap,
    required this.onGoalChanged,
    required this.onEdited,
    required this.onCandidate,
    required this.onKeepOverlap,
    this.showTargetMenu = true,
    this.readOnly = false,
    this.dateLabel,
    this.firstDate,
    super.key,
  });

  final ActionEditor editor;
  final String menuLabel;
  final String selectedTarget;
  final bool isInitialTarget;
  final List<SetupTargetOption> targets;
  final ValueChanged<int> onSelectTarget;
  final String goalText;
  final ActionIssues issues;
  final bool showErrors;
  final ActionOverlapNotice? overlap;
  final ValueChanged<String> onGoalChanged;
  final VoidCallback onEdited;
  final ValueChanged<ClockTime> onCandidate;
  final VoidCallback onKeepOverlap;

  /// セットアップ中の到達先の切り替え。既存アクションの編集では出さない。
  final bool showTargetMenu;

  /// 完了した区間を見せるだけで、入力を受け付けない。
  final bool readOnly;

  /// 開始日欄の見出しを差し替える。進行中の区間では「次回の予定日」。
  final String? dateLabel;

  /// 日付選択で選べる最初の日。
  final CalendarDate? firstDate;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final bool timed = editor.kind == SetupConditionKind.time;
    final ValueNotifier<Set<String>> expanded = useState(<String>{});
    final TextEditingController content = useBoundController(
      editor.content,
      (String value) => editor.content = value,
    );
    final TextEditingController date = useBoundController(
      editor.startDateText,
      (String value) => editor.startDateText = value,
    );
    final TextEditingController startTime = useBoundController(
      editor.startTimeText,
      (String value) => editor.startTimeText = value,
    );
    final TextEditingController endTime = useBoundController(
      editor.endTimeText,
      (String value) => editor.endTimeText = value,
    );
    final TextEditingController startText = useBoundController(
      editor.startText,
      (String value) => editor.startText = value,
    );
    final TextEditingController endText = useBoundController(
      editor.endText,
      (String value) => editor.endText = value,
    );
    final TextEditingController place = useBoundController(
      editor.place,
      (String value) => editor.place = value,
    );
    final TextEditingController interval = useBoundController(
      editor.intervalText,
      (String value) => editor.intervalText = value,
    );
    final TextEditingController lead = useBoundController(
      editor.leadText,
      (String value) => editor.leadText = value,
    );
    final TextEditingController notificationTime = useBoundController(
      editor.notificationTimeText,
      (String value) => editor.notificationTimeText = value,
    );
    final TextEditingController goal = useBoundController(
      goalText,
      onGoalChanged,
    );

    String? error(FieldIssue? issue) =>
        showErrors ? fieldMessage(l10n, issue) : null;

    bool open(String id, bool invalid) =>
        expanded.value.contains(id) || (showErrors && invalid);

    void toggle(String id) {
      final Set<String> next = <String>{...expanded.value};
      if (!next.add(id)) {
        next.remove(id);
      }
      expanded.value = next;
    }

    final int? intervalCount = parseAtLeast(editor.intervalText, 1);
    final int? leadCount = parseAtLeast(editor.leadText, 0);
    final int? goalCount = parseAtLeast(goal.text, 1);
    final String completionValue = timed
        ? editor.endTimeText
        : (editor.endText.trim().isEmpty
              ? l10n.setupEndTextHint
              : editor.endText.trim());
    final String startValue = timed
        ? editor.startTimeText
        : (editor.startText.trim().isEmpty
              ? l10n.setupStartTextHint
              : editor.startText.trim());
    final bool completionMuted = !timed && editor.endText.trim().isEmpty;
    final bool startMuted = !timed && editor.startText.trim().isEmpty;

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 16),
      children: <Widget>[
        IgnorePointer(
          ignoring: readOnly,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (showTargetMenu) ...<Widget>[
                SetupTargetMenu(
                  label: menuLabel,
                  selected: selectedTarget,
                  options: targets,
                  onSelect: onSelectTarget,
                  menuKey: const ValueKey<String>('setup-action-target-menu'),
                  optionKeyPrefix: 'setup-action-target-option',
                ),
                const SizedBox(height: 20),
              ],
              Text(
                l10n.setupActionHeading,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.setupActionIntro,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              _FieldCard(
                label: l10n.setupContentLabel,
                child: SetupTextField(
                  fieldKey: const ValueKey<String>('action-content'),
                  controller: content,
                  hint: l10n.setupContentHint,
                  error: error(issues.content),
                  onChanged: (_) => onEdited(),
                ),
              ),
              const SizedBox(height: 12),
              _SummaryCard(
                cardKey: const ValueKey<String>('action-start-date'),
                // 段1以外は、開始日が予定であることをラベルで示す。
                label:
                    dateLabel ??
                    (isInitialTarget
                        ? l10n.setupStartDateLabel
                        : l10n.setupPlannedStartDateLabel),
                value: editor.startDateText,
                icon: Icons.calendar_today_outlined,
                error: error(issues.date),
                onTap: () => _pickDate(context, date),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.setupConditionLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _KindPill(
                      label: l10n.setupConditionTime,
                      icon: Icons.schedule,
                      selected: timed,
                      onTap: () {
                        editor.kind = SetupConditionKind.time;
                        onEdited();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _KindPill(
                      label: l10n.setupConditionText,
                      icon: Icons.notes_outlined,
                      selected: !timed,
                      onTap: () {
                        editor.kind = SetupConditionKind.text;
                        onEdited();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: _SummaryCard(
                      cardKey: const ValueKey<String>('setup-start'),
                      label: timed
                          ? l10n.setupStartTimeLabel
                          : l10n.setupStartTextLabel,
                      value: startValue,
                      muted: startMuted,
                      icon: timed ? Icons.schedule : Icons.notes_outlined,
                      error: error(timed ? issues.startTime : issues.startText),
                      expanded:
                          !timed && open('start', issues.startText != null),
                      onTap: () {
                        if (timed) {
                          _pickTime(context, startTime);
                        } else {
                          toggle('start');
                        }
                      },
                      details: timed
                          ? null
                          : SetupTextField(
                              controller: startText,
                              hint: l10n.setupStartTextHint,
                              error: error(issues.startText),
                              onChanged: (_) => onEdited(),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      cardKey: const ValueKey<String>('setup-completion'),
                      label: l10n.setupCompletionLabel,
                      value: completionValue,
                      muted: completionMuted,
                      icon: Icons.flag_outlined,
                      error: error(
                        timed ? issues.endTime ?? issues.range : issues.endText,
                      ),
                      expanded:
                          !timed && open('completion', issues.endText != null),
                      onTap: () {
                        if (timed) {
                          _pickTime(context, endTime);
                        } else {
                          toggle('completion');
                        }
                      },
                      details: timed
                          ? null
                          : SetupTextField(
                              controller: endText,
                              hint: l10n.setupEndTextHint,
                              error: error(issues.endText),
                              onChanged: (_) => onEdited(),
                            ),
                    ),
                  ),
                ],
              ),
              if (overlap != null) ...<Widget>[
                const SizedBox(height: 12),
                SetupOverlapNotice(
                  overlap: overlap!,
                  onCandidate: (ClockTime start) {
                    if (!editor.applyCandidate(start)) {
                      return;
                    }
                    startTime.text = editor.startTimeText;
                    endTime.text = editor.endTimeText;
                    onCandidate(start);
                  },
                  onKeep: onKeepOverlap,
                ),
              ],
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: _SummaryCard(
                      label: l10n.setupPlaceLabel,
                      value: editor.place.trim().isEmpty
                          ? l10n.setupPlaceHint
                          : editor.place.trim(),
                      muted: editor.place.trim().isEmpty,
                      icon: Icons.place_outlined,
                      expanded: open('place', false),
                      onTap: () => toggle('place'),
                      details: SetupTextField(
                        controller: place,
                        hint: l10n.setupPlaceHint,
                        onChanged: (_) => onEdited(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      label: l10n.setupIntervalLabel,
                      value: intervalCount == null
                          ? editor.intervalText
                          : l10n.setupIntervalEvery(intervalCount),
                      icon: Icons.repeat,
                      error: error(issues.interval),
                      expanded: open('interval', issues.interval != null),
                      onTap: () => toggle('interval'),
                      details: SetupTextField(
                        controller: interval,
                        helper: l10n.setupIntervalHelp,
                        keyboardType: TextInputType.number,
                        error: error(issues.interval),
                        onChanged: (_) => onEdited(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: _SummaryCard(
                      value: _reminderValue(l10n, timed, leadCount),
                      icon: Icons.notifications_outlined,
                      error: error(
                        timed ? issues.lead : issues.notificationTime,
                      ),
                      expanded: open(
                        'reminder',
                        timed
                            ? issues.lead != null
                            : issues.notificationTime != null,
                      ),
                      onTap: () => toggle('reminder'),
                      details: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SwitchListTile(
                            contentPadding: EdgeInsetsDirectional.zero,
                            title: Text(l10n.setupReminderLabel),
                            value: editor.reminder,
                            onChanged: (bool value) {
                              editor.reminder = value;
                              onEdited();
                            },
                          ),
                          if (editor.reminder && timed)
                            SetupTextField(
                              controller: lead,
                              label: l10n.setupLeadMinutesLabel,
                              keyboardType: TextInputType.number,
                              error: error(issues.lead),
                              onChanged: (_) => onEdited(),
                            ),
                          if (editor.reminder && !timed)
                            _TimeButton(
                              label: l10n.setupNotificationTimeLabel,
                              value: editor.notificationTimeText,
                              error: error(issues.notificationTime),
                              onPick: () =>
                                  _pickTime(context, notificationTime),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryCard(
                      label: l10n.setupGoalCountLabel,
                      value: goalCount == null
                          ? goal.text
                          : l10n.setupGoalCount(goalCount),
                      icon: Icons.bolt,
                      iconColor: theme.colorScheme.secondary,
                      error: error(issues.goal),
                      expanded: open('goal', issues.goal != null),
                      onTap: () => toggle('goal'),
                      details: SetupTextField(
                        fieldKey: const ValueKey<String>('action-goal'),
                        controller: goal,
                        keyboardType: TextInputType.number,
                        error: error(issues.goal),
                        onChanged: (_) => onEdited(),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _reminderValue(AppLocalizations l10n, bool timed, int? leadCount) {
    if (!editor.reminder) {
      return l10n.setupReminderOff;
    }
    if (timed) {
      return leadCount == null
          ? editor.leadText
          : l10n.setupReminderLead(leadCount);
    }
    return editor.notificationTimeText;
  }

  Future<void> _pickDate(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final CalendarDate? current = parseDate(controller.text);
    final CalendarDate? earliest = firstDate;
    final DateTime first = earliest == null
        ? DateTime(2000)
        : DateTime(earliest.year, earliest.month, earliest.day);
    DateTime initial = current == null
        ? DateTime(editorFallbackDate.year, 1, 1)
        : DateTime(current.year, current.month, current.day);
    if (initial.isBefore(first)) {
      initial = first;
    }
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime(2100),
    );
    if (picked == null || !context.mounted) {
      return;
    }
    controller.text = formatDate(
      CalendarDate(year: picked.year, month: picked.month, day: picked.day),
    );
    onEdited();
  }

  Future<void> _pickTime(
    BuildContext context,
    TextEditingController controller,
  ) async {
    final ClockTime? current = parseClock(controller.text);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: current?.hour ?? 7,
        minute: current?.minute ?? 0,
      ),
    );
    if (picked == null || !context.mounted) {
      return;
    }
    controller.text = formatClock(
      ClockTime(hour: picked.hour, minute: picked.minute),
    );
    onEdited();
  }
}

class _FieldCard extends StatelessWidget {
  const _FieldCard({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _KindPill extends StatelessWidget {
  const _KindPill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color foreground = selected
        ? colors.primary
        : colors.onSurfaceVariant;
    final Color background = selected
        ? colors.primary.withValues(alpha: 0.12)
        : colors.surfaceContainerHighest;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.value,
    required this.icon,
    required this.onTap,
    this.label,
    this.cardKey,
    this.muted = false,
    this.iconColor,
    this.error,
    this.expanded = false,
    this.details,
  });

  final Key? cardKey;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final bool muted;
  final String? label;
  final Color? iconColor;
  final String? error;
  final bool expanded;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color accent = iconColor ?? colors.primary;

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            key: cardKey,
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Row(
              children: <Widget>[
                Icon(icon, color: accent),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (label != null) ...<Widget>[
                        Text(
                          label!,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: muted ? colors.onSurfaceVariant : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              error!,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ],
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: expanded && details != null
                ? Padding(
                    padding: const EdgeInsetsDirectional.only(top: 12),
                    child: details,
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({
    required this.label,
    required this.value,
    required this.onPick,
    this.error,
  });

  final String label;
  final String value;
  final VoidCallback onPick;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.schedule),
          label: Text(value),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 4),
            child: Text(
              error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: child,
      ),
    );
  }
}
