import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/scheduled_session/application/review_occurrence.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/schedule_math.dart';
import 'package:ayumion/shared/domain/scheduled_action_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// この回の実績と、今後の定義編集を分けて示す。
Future<void> showOccurrenceReviewSheet({
  required BuildContext context,
  required DayActionRow action,
  required CalendarDate today,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext context) {
      return OccurrenceReviewSheet(action: action, today: today);
    },
  );
}

class OccurrenceReviewSheet extends HookConsumerWidget {
  const OccurrenceReviewSheet({
    required this.action,
    required this.today,
    super.key,
  });

  final DayActionRow action;
  final CalendarDate today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final ValueNotifier<bool> busy = useState(false);
    final ValueNotifier<String?> failure = useState<String?>(null);
    final bool pastOrToday =
        calendarDayNumber(action.executedOn) <= calendarDayNumber(today);
    final bool canRecord =
        pastOrToday && action.status != ScheduledActionStatus.completed;
    final bool canUndo =
        pastOrToday &&
        action.status == ScheduledActionStatus.completed &&
        action.sessionId != null;
    final String dateLabel = MaterialLocalizations.of(context).formatFullDate(
      DateTime(
        action.executedOn.year,
        action.executedOn.month,
        action.executedOn.day,
      ),
    );

    Future<void> record() async {
      await _run(context, ref, busy, failure, () {
        return ref
            .read(reviewOccurrenceProvider)
            .recordCompleted(
              mainTargetId: action.mainTargetId,
              sectionId: action.sectionId,
              executedOn: action.executedOn,
              nowUtc: _nowUtc(ref),
              utcOffset: _offset(ref),
            );
      });
    }

    Future<void> undo() async {
      final int? sessionId = action.sessionId;
      if (sessionId == null) {
        return;
      }
      await _run(context, ref, busy, failure, () {
        return ref
            .read(reviewOccurrenceProvider)
            .undoCompleted(
              sessionId: sessionId,
              nowUtc: _nowUtc(ref),
              utcOffset: _offset(ref),
            );
      });
    }

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        key: const ValueKey<String>('review-sheet'),
        padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _Badge(label: l10n.reviewOccurrenceBadge(dateLabel)),
                  ),
                ),
                const SizedBox(width: 8),
                _Badge(label: _sheetStatus(l10n, action.status)),
              ],
            ),
            const SizedBox(height: 12),
            Text(action.name, style: Theme.of(context).textTheme.headlineSmall),
            if (action.mainTargetVision.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                action.mainTargetVision,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            _DetailCard(
              rows: <_DetailRow>[
                _DetailRow(
                  l10n.reviewScheduledTime,
                  _scheduledTime(l10n, action),
                ),
                _DetailRow(
                  l10n.actionStartCondition,
                  _condition(l10n, action.startTime, action.startText),
                ),
                _DetailRow(
                  l10n.actionCompletionCondition,
                  _condition(
                    l10n,
                    action.completionTime,
                    action.completionText,
                  ),
                ),
                _DetailRow(l10n.reviewTreatment, l10n.reviewNoPenalty),
              ],
            ),
            const SizedBox(height: 12),
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.info_outline, color: colors.onPrimaryContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.reviewRecordScopeTitle,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(color: colors.onPrimaryContainer),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.reviewRecordScopeBody,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: colors.onPrimaryContainer),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (failure.value != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                failure.value!,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.error),
              ),
            ],
            const SizedBox(height: 16),
            if (canRecord)
              FilledButton.icon(
                key: const ValueKey<String>('review-record'),
                onPressed: busy.value ? null : record,
                icon: const Icon(Icons.check),
                label: Text(l10n.reviewRecordButton),
              ),
            if (canUndo)
              FilledButton.icon(
                key: const ValueKey<String>('review-undo'),
                onPressed: busy.value ? null : undo,
                icon: const Icon(Icons.undo),
                label: Text(l10n.reviewUndoButton),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey<String>('review-edit-definition'),
              onPressed: busy.value
                  ? null
                  : () {
                      final GoRouter router = GoRouter.of(context);
                      final String location =
                          '/action/edit/${action.mainTargetId}/${action.actionId}';
                      Navigator.of(context).pop();
                      router.push(location);
                    },
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.reviewEditDefinition),
            ),
            TextButton(
              key: const ValueKey<String>('review-close'),
              onPressed: busy.value ? null : () => Navigator.of(context).pop(),
              child: Text(l10n.reviewClose),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelMedium),
    );
  }
}

class _DetailRow {
  const _DetailRow(this.label, this.value);

  final String label;
  final String value;
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.rows});

  final List<_DetailRow> rows;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(12),
        child: Column(
          children: <Widget>[
            for (var index = 0; index < rows.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      rows[index].label,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      rows[index].value,
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> _run(
  BuildContext context,
  WidgetRef ref,
  ValueNotifier<bool> busy,
  ValueNotifier<String?> failure,
  Future<void> Function() command,
) async {
  final AppLocalizations l10n = AppLocalizations.of(context);
  busy.value = true;
  failure.value = null;
  try {
    await command();
    ref.invalidate(homeSnapshotProvider);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  } on ReviewCommandException {
    if (context.mounted) {
      failure.value = l10n.reviewCommandFailed;
    }
  } catch (_) {
    if (context.mounted) {
      failure.value = l10n.reviewCommandFailed;
    }
  } finally {
    if (context.mounted) {
      busy.value = false;
    }
  }
}

DateTime _nowUtc(WidgetRef ref) => ref.read(wallClockProvider)().toUtc();

Duration _offset(WidgetRef ref) => ref.read(wallClockProvider)().timeZoneOffset;

String _sheetStatus(AppLocalizations l10n, ScheduledActionStatus status) {
  switch (status) {
    case ScheduledActionStatus.completed:
      return l10n.detailStatusCompleted;
    case ScheduledActionStatus.started:
      return l10n.detailStatusStarted;
    case ScheduledActionStatus.incomplete:
      return l10n.reviewStatusOpen;
  }
}

String _scheduledTime(AppLocalizations l10n, DayActionRow action) {
  if (action.startTime != null && action.completionTime != null) {
    return l10n.reviewTimeRange(
      formatClock(action.startTime!),
      formatClock(action.completionTime!),
    );
  }
  return _condition(l10n, action.startTime, action.startText);
}

String _condition(AppLocalizations l10n, ClockTime? time, String? text) {
  if (time != null && text != null && text.isNotEmpty) {
    return l10n.actionTimeAndText(formatClock(time), text);
  }
  if (time != null) {
    return formatClock(time);
  }
  if (text != null && text.isNotEmpty) {
    return text;
  }
  return l10n.reviewValueMissing;
}
