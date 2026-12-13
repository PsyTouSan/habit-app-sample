import 'package:ayumion/features/main_target/application/setup_draft.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_fields.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_flow.dart';
import 'package:ayumion/features/main_target/presentation/widgets/setup/setup_overlap_notice.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

/// 1枚のアクションカードの中身。行動内容、開始日、条件、目標連続回数を入れる。
class CreateActionForm extends HookWidget {
  const CreateActionForm({
    required this.editor,
    required this.sectionIndex,
    required this.contentLabel,
    required this.isFirstStage,
    this.startDateEditable = true,
    required this.issues,
    required this.showErrors,
    required this.onEdited,
    required this.onStartDateTouched,
    required this.onCandidate,
    required this.onKeepOverlap,
    this.subTarget,
    this.overlap,
    super.key,
  });

  final ActionEditor editor;
  final int sectionIndex;
  final String contentLabel;
  final bool isFirstStage;
  final bool startDateEditable;
  final ActionIssues issues;
  final bool showErrors;
  final VoidCallback onEdited;
  final VoidCallback onStartDateTouched;
  final ValueChanged<ClockTime> onCandidate;
  final VoidCallback onKeepOverlap;
  final SubTargetEditor? subTarget;
  final ActionOverlapNotice? overlap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Color accent = theme.colorScheme.primary;
    final bool timed = editor.kind == SetupConditionKind.time;
    final TextEditingController content = useBoundController(
      editor.content,
      (String value) => editor.content = value,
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
    final TextEditingController goal = useBoundController(
      editor.goalText,
      (String value) => editor.goalText = value,
    );
    final TextEditingController vision = useBoundController(
      subTarget?.vision ?? '',
      (String value) {
        final SubTargetEditor? target = subTarget;
        if (target != null) {
          target.vision = value;
        }
      },
    );
    final ValueNotifier<bool> visionOpen = useState(
      subTarget != null && subTarget!.vision.trim().isNotEmpty,
    );

    String? error(FieldIssue? issue) =>
        showErrors ? fieldMessage(l10n, issue) : null;
    final TextStyle? labelStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w700,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _RequiredLabel(text: contentLabel, style: labelStyle),
        const SizedBox(height: 8),
        SetupTextField(
          fieldKey: ValueKey<String>('action-content-$sectionIndex'),
          controller: content,
          hint: l10n.setupContentHint,
          error: error(issues.content),
          onChanged: (_) => onEdited(),
        ),
        const SizedBox(height: 16),
        _RequiredLabel(
          text: isFirstStage
              ? l10n.setupStartDateLabel
              : l10n.setupPlannedStartDateLabel,
          style: labelStyle,
        ),
        const SizedBox(height: 8),
        _PickerField(
          fieldKey: ValueKey<String>('action-start-date-$sectionIndex'),
          value: editor.startDateText,
          icon: Icons.calendar_today_outlined,
          accent: accent,
          error: error(issues.date),
          enabled: startDateEditable,
          onTap: () => _pickDate(context),
        ),
        if (subTarget != null) ...<Widget>[
          const SizedBox(height: 16),
          _VisionField(
            id: subTarget!.id,
            open: visionOpen.value,
            accent: accent,
            controller: vision,
            onToggle: () => visionOpen.value = !visionOpen.value,
            onChanged: (_) => onEdited(),
          ),
        ],
        const SizedBox(height: 16),
        Text(l10n.actionPlanConditionTypeLabel, style: labelStyle),
        const SizedBox(height: 8),
        _ConditionToggle(
          timed: timed,
          accent: accent,
          onChanged: (bool value) {
            editor.kind = value
                ? SetupConditionKind.time
                : SetupConditionKind.text;
            onEdited();
          },
        ),
        const SizedBox(height: 12),
        if (timed)
          _Pair(
            left: _PickerField(
              fieldKey: ValueKey<String>('action-start-time-$sectionIndex'),
              label: l10n.setupStartTimeLabel,
              value: editor.startTimeText,
              icon: Icons.schedule,
              accent: accent,
              error: error(issues.startTime),
              onTap: () => _pickTime(
                context,
                editor.startTimeText,
                (ClockTime time) => editor.startTimeText = formatClock(time),
              ),
            ),
            right: _PickerField(
              fieldKey: ValueKey<String>('action-end-time-$sectionIndex'),
              label: l10n.setupCompletionLabel,
              value: editor.endTimeText,
              icon: Icons.flag_outlined,
              accent: accent,
              error: error(issues.endTime ?? issues.range),
              onTap: () => _pickTime(
                context,
                editor.endTimeText,
                (ClockTime time) => editor.endTimeText = formatClock(time),
              ),
            ),
          )
        else
          _Pair(
            left: SetupTextField(
              fieldKey: ValueKey<String>('action-start-text-$sectionIndex'),
              label: l10n.setupStartTextLabel,
              controller: startText,
              hint: l10n.setupStartTextHint,
              error: error(issues.startText),
              onChanged: (_) => onEdited(),
            ),
            right: SetupTextField(
              fieldKey: ValueKey<String>('action-end-text-$sectionIndex'),
              label: l10n.setupEndTextLabel,
              controller: endText,
              hint: l10n.setupEndTextHint,
              error: error(issues.endText),
              onChanged: (_) => onEdited(),
            ),
          ),
        if (overlap != null) ...<Widget>[
          const SizedBox(height: 12),
          SetupOverlapNotice(
            noticeKey: ValueKey<String>('setup-overlap-$sectionIndex'),
            keepKey: ValueKey<String>('setup-keep-overlap-$sectionIndex'),
            overlap: overlap!,
            onCandidate: (ClockTime start) {
              if (!editor.applyCandidate(start)) {
                return;
              }
              onCandidate(start);
            },
            onKeep: onKeepOverlap,
          ),
        ],
        const SizedBox(height: 12),
        _Pair(
          left: SetupTextField(
            label: l10n.setupPlaceLabel,
            controller: place,
            hint: l10n.setupPlaceHint,
            onChanged: (_) => onEdited(),
          ),
          right: SetupTextField(
            label: l10n.setupIntervalLabel,
            controller: interval,
            helper: l10n.setupIntervalHelp,
            keyboardType: TextInputType.number,
            error: error(issues.interval),
            onChanged: (_) => onEdited(),
          ),
        ),
        const SizedBox(height: 12),
        _Pair(
          left: _ReminderField(
            editor: editor,
            timed: timed,
            lead: lead,
            error: error(timed ? issues.lead : issues.notificationTime),
            onEdited: onEdited,
            onPickNotification: () => _pickTime(
              context,
              editor.notificationTimeText,
              (ClockTime time) =>
                  editor.notificationTimeText = formatClock(time),
            ),
          ),
          right: SetupTextField(
            fieldKey: ValueKey<String>('action-goal-$sectionIndex'),
            label: l10n.setupGoalCountLabel,
            controller: goal,
            keyboardType: TextInputType.number,
            error: error(issues.goal),
            onChanged: (_) => onEdited(),
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final CalendarDate? current = parseDate(editor.startDateText);
    final DateTime initial = current == null
        ? DateTime(editorFallbackDate.year, 1, 1)
        : DateTime(current.year, current.month, current.day);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !context.mounted) {
      return;
    }
    editor.startDateText = formatDate(
      CalendarDate(year: picked.year, month: picked.month, day: picked.day),
    );
    onStartDateTouched();
    onEdited();
  }

  Future<void> _pickTime(
    BuildContext context,
    String currentText,
    ValueChanged<ClockTime> assign,
  ) async {
    final ClockTime? current = parseClock(currentText);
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
    assign(ClockTime(hour: picked.hour, minute: picked.minute));
    onEdited();
  }
}

class _RequiredLabel extends StatelessWidget {
  const _RequiredLabel({required this.text, required this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: text,
        children: <InlineSpan>[
          TextSpan(
            text: ' *',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
      ),
      style: style,
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: left),
        const SizedBox(width: 12),
        Expanded(child: right),
      ],
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.value,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.fieldKey,
    this.label,
    this.error,
    this.enabled = true,
  });

  final Key? fieldKey;
  final String? label;
  final String value;
  final IconData icon;
  final Color accent;
  final String? error;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(label!, style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
        ],
        InkWell(
          key: fieldKey,
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              enabled: enabled,
              isDense: true,
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerLowest,
              errorText: error,
              suffixIcon: Icon(icon, color: accent),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(value, style: theme.textTheme.bodyLarge),
          ),
        ),
      ],
    );
  }
}

class _ConditionToggle extends StatelessWidget {
  const _ConditionToggle({
    required this.timed,
    required this.accent,
    required this.onChanged,
  });

  final bool timed;
  final Color accent;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(4),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _TogglePill(
                label: l10n.actionPlanConditionTime,
                icon: Icons.schedule,
                selected: timed,
                accent: accent,
                onTap: () => onChanged(true),
              ),
            ),
            Expanded(
              child: _TogglePill(
                label: l10n.actionPlanConditionText,
                icon: Icons.notes_outlined,
                selected: !timed,
                accent: accent,
                onTap: () => onChanged(false),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TogglePill extends StatelessWidget {
  const _TogglePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color foreground = selected
        ? accent
        : theme.colorScheme.onSurfaceVariant;
    return Material(
      color: selected
          ? theme.colorScheme.surfaceContainerLowest
          : Colors.transparent,
      elevation: selected ? 1 : 0,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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

class _VisionField extends StatelessWidget {
  const _VisionField({
    required this.id,
    required this.open,
    required this.accent,
    required this.controller,
    required this.onToggle,
    required this.onChanged,
  });

  final int id;
  final bool open;
  final Color accent;
  final TextEditingController controller;
  final VoidCallback onToggle;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Material(
          color: colors.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.outlineVariant),
          ),
          child: InkWell(
            key: ValueKey<String>('sub-vision-toggle-$id'),
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
              child: Row(
                children: <Widget>[
                  Icon(Icons.add, size: 18, color: accent),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      l10n.actionPlanVisionToggle,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      child: Text(
                        l10n.actionPlanOptional,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.keyboard_arrow_down, color: accent),
                ],
              ),
            ),
          ),
        ),
        if (open) ...<Widget>[
          const SizedBox(height: 8),
          SetupTextField(
            fieldKey: ValueKey<String>('sub-vision-$id'),
            controller: controller,
            hint: l10n.actionPlanVisionHint,
            maxLines: 3,
            onChanged: onChanged,
          ),
        ],
      ],
    );
  }
}

class _ReminderField extends StatelessWidget {
  const _ReminderField({
    required this.editor,
    required this.timed,
    required this.lead,
    required this.onEdited,
    required this.onPickNotification,
    this.error,
  });

  final ActionEditor editor;
  final bool timed;
  final TextEditingController lead;
  final String? error;
  final VoidCallback onEdited;
  final VoidCallback onPickNotification;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SwitchListTile(
          contentPadding: EdgeInsetsDirectional.zero,
          title: Text(
            editor.reminder ? l10n.setupReminderLabel : l10n.setupReminderOff,
          ),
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
            error: error,
            onChanged: (_) => onEdited(),
          ),
        if (editor.reminder && !timed)
          _PickerField(
            label: l10n.setupNotificationTimeLabel,
            value: editor.notificationTimeText,
            icon: Icons.notifications_outlined,
            accent: theme.colorScheme.secondary,
            error: error,
            onTap: onPickNotification,
          ),
      ],
    );
  }
}
