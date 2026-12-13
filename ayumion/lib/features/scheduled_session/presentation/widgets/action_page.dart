import 'dart:async';
import 'dart:math' as math;

import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/scheduled_session/application/action_board.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/schedule_math.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 直近のアクション。開始前と実行中を同じタブで切り替える。
class ActionPage extends HookConsumerWidget {
  const ActionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = ref.watch(wallClockProvider)();
    final AsyncValue<HomeSnapshot> snapshot = ref.watch(homeSnapshotProvider);
    final int? focusMainTargetId = ref.watch(actionFocusRequestProvider);

    return SafeArea(
      child: snapshot.when(
        data: (HomeSnapshot data) {
          final ActionBoard board = const ActionBoardBuilder().build(
            targets: data.targets,
            sessions: data.sessions,
            now: now,
            utcOffset: now.timeZoneOffset,
            focusMainTargetId: focusMainTargetId,
          );
          if (board.focus == null) {
            return const _ActionMessage(messageKey: 'action-page');
          }
          if (board.focus!.running) {
            return _RunningAction(
              focus: board.focus!,
              now: now,
              utcOffset: now.timeZoneOffset,
            );
          }
          return _ReadyAction(
            focus: board.focus!,
            later: board.later,
            now: now,
            today: data.today,
            utcOffset: now.timeZoneOffset,
          );
        },
        error: (_, _) => _ActionMessage(
          message: l10n.setupLoadFailed,
          actionLabel: l10n.setupRetry,
          onRetry: () => ref.invalidate(homeSnapshotProvider),
        ),
        loading: () => const _ActionMessage(message: null),
      ),
    );
  }
}

class _ActionMessage extends StatelessWidget {
  const _ActionMessage({
    this.message,
    this.actionLabel,
    this.onRetry,
    this.messageKey,
  });

  final String? message;
  final String? actionLabel;
  final VoidCallback? onRetry;
  final String? messageKey;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String text = message ?? l10n.actionPlaceholder;
    return Center(
      key: messageKey == null ? null : ValueKey<String>(messageKey!),
      child: message == null && messageKey == null
          ? const CircularProgressIndicator()
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(message == null ? text : message!),
                if (onRetry != null) ...<Widget>[
                  const SizedBox(height: 12),
                  TextButton(onPressed: onRetry, child: Text(actionLabel!)),
                ],
              ],
            ),
    );
  }
}

class _ReadyAction extends HookConsumerWidget {
  const _ReadyAction({
    required this.focus,
    required this.later,
    required this.now,
    required this.today,
    required this.utcOffset,
  });

  final ActionOccurrence focus;
  final List<ActionOccurrence> later;
  final DateTime now;
  final CalendarDate today;
  final Duration utcOffset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final ValueNotifier<bool> busy = useState(false);
    final ValueNotifier<String?> error = useState<String?>(null);
    final String focusSlot = _slotKey(focus);
    final ValueNotifier<String?> selectedSlot = useState<String?>(focusSlot);
    useEffect(() {
      selectedSlot.value = focusSlot;
      return null;
    }, <Object?>[focusSlot]);
    final List<ActionOccurrence> queue = _displayQueue(focus, later);
    final ActionOccurrence shown = _selectedOccurrence(
      queue: queue,
      selectedSlot: selectedSlot.value,
      focus: focus,
    );
    final String? remaining = _remainingLabel(
      l10n: l10n,
      now: now,
      occurrence: shown,
      utcOffset: utcOffset,
    );

    return ListView(
      key: const ValueKey<String>('action-page'),
      padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 24),
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(
              l10n.actionUpNext,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                letterSpacing: 0.6,
              ),
            ),
            const Spacer(),
            OutlinedButton.icon(
              key: const ValueKey<String>('action-edit'),
              onPressed: busy.value
                  ? null
                  : () => context.push(
                      '/action/edit/${shown.mainTargetId}/${shown.actionId}',
                    ),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(l10n.actionEdit),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Material(
          color: colors.surfaceContainerLow,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: colors.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _SoftChip(
                      icon: Icons.local_fire_department_outlined,
                      label: l10n.actionStreak(
                        shown.consecutiveCount,
                        shown.goalCount,
                      ),
                    ),
                    const Spacer(),
                    if (remaining != null)
                      _SoftChip(icon: Icons.schedule, label: remaining),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  shown.definition.content,
                  key: const ValueKey<String>('action-focus-name'),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.actionForVision(shown.mainTargetVision),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                _FactRow(
                  icon: Icons.schedule_outlined,
                  label: l10n.actionStartCondition,
                  value: _conditionText(
                    l10n,
                    shown.definition.startCondition.time,
                    shown.definition.startCondition.text,
                  ),
                ),
                _FactRow(
                  icon: Icons.flag_outlined,
                  value: _conditionText(
                    l10n,
                    shown.definition.completionCondition.time,
                    shown.definition.completionCondition.text,
                  ),
                  label: l10n.actionCompletionCondition,
                ),
                if (shown.definition.place != null)
                  _FactRow(
                    icon: Icons.place_outlined,
                    label: l10n.setupPlaceLabel,
                    value: shown.definition.place!,
                  ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey<String>('action-start'),
                    onPressed: busy.value
                        ? null
                        : () => _start(context, ref, busy, error, shown),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(l10n.actionStartNow),
                  ),
                ),
                if (error.value != null) ...<Widget>[
                  const SizedBox(height: 8),
                  Text(
                    error.value!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (later.isNotEmpty) ...<Widget>[
          const SizedBox(height: 28),
          Text(
            l10n.actionLaterHeading,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          for (final ActionOccurrence item in queue) ...<Widget>[
            _LaterCard(
              item: item,
              today: today,
              l10n: l10n,
              selected: _slotKey(item) == _slotKey(shown),
              onTap: () => selectedSlot.value = _slotKey(item),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    ValueNotifier<bool> busy,
    ValueNotifier<String?> error,
    ActionOccurrence occurrence,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    busy.value = true;
    error.value = null;
    try {
      final session = await ref
          .read(executeSessionProvider)
          .start(
            mainTargetId: occurrence.mainTargetId,
            sectionId: occurrence.sectionId,
            executedOn: occurrence.scheduledOn,
          );
      ref
          .read(sessionStartedAtProvider.notifier)
          .remember(session.id, ref.read(wallClockProvider)());
      ref.invalidate(homeSnapshotProvider);
    } catch (_) {
      if (context.mounted) {
        error.value = l10n.actionCommandFailed;
      }
    } finally {
      busy.value = false;
    }
  }
}

class _RunningAction extends HookConsumerWidget {
  const _RunningAction({
    required this.focus,
    required this.now,
    required this.utcOffset,
  });

  final ActionOccurrence focus;
  final DateTime now;
  final Duration utcOffset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final ValueNotifier<int> ticks = useState(0);
    final ValueNotifier<bool> busy = useState(false);
    final ValueNotifier<bool> paused = useState(false);
    final ValueNotifier<Duration> pausedBefore = useState(Duration.zero);
    final ValueNotifier<DateTime?> pauseStartedAt = useState<DateTime?>(null);
    final ValueNotifier<bool> signaled = useState(false);
    final ValueNotifier<String?> error = useState<String?>(null);
    final Map<int, DateTime> startedAt = ref.watch(sessionStartedAtProvider);
    final DateTime origin = _origin(startedAt, now);
    final DateTime clock = ref.read(wallClockProvider)();
    final Duration elapsed = activeElapsed(
      now: clock,
      startedAt: origin,
      pausedBefore: pausedBefore.value,
      pauseStartedAt: pauseStartedAt.value,
    );
    final Duration? goal = focus.definition.timeRange?.duration;
    final double progress = goal == null || goal.inSeconds == 0
        ? 0
        : (elapsed.inSeconds / goal.inSeconds).clamp(0, 1).toDouble();
    final bool due =
        !paused.value &&
        goal != null &&
        goal > Duration.zero &&
        elapsed >= goal &&
        !signaled.value;

    useEffect(() {
      paused.value = false;
      pausedBefore.value = Duration.zero;
      pauseStartedAt.value = null;
      signaled.value = false;
      return null;
    }, <Object?>[focus.sessionId]);

    useEffect(() {
      final Timer timer = Timer.periodic(const Duration(seconds: 1), (_) {
        ticks.value += 1;
      });
      return timer.cancel;
    }, <Object?>[focus.sessionId]);

    useEffect(() {
      if (!due) {
        return null;
      }
      signaled.value = true;
      unawaited(ref.read(runningTimerFeedbackProvider).play());
      return null;
    }, <Object?>[due, focus.sessionId]);

    final String? startedLabel = _startedLabel(l10n);

    return Column(
      key: const ValueKey<String>('action-running'),
      children: <Widget>[
        Expanded(
          child: ListView(
            key: const ValueKey<String>('action-page'),
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 12),
            children: <Widget>[
              Row(
                children: <Widget>[
                  _SoftChip(icon: Icons.circle, label: l10n.actionRunning),
                  const Spacer(),
                  if (startedLabel != null)
                    Text(
                      startedLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                focus.definition.content,
                key: const ValueKey<String>('action-focus-name'),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (_subtitle(focus).isNotEmpty) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  _subtitle(focus),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: 28),
              Center(
                child: _ElapsedRing(
                  progress: progress,
                  elapsed: _formatDuration(elapsed),
                  goal: goal == null
                      ? null
                      : l10n.actionGoalDuration(_formatDuration(goal)),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: FilledButton.icon(
                  key: ValueKey<String>(
                    paused.value ? 'action-timer-resume' : 'action-timer-pause',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.secondaryContainer,
                    foregroundColor: colors.onSecondaryContainer,
                  ),
                  onPressed: () =>
                      _togglePause(ref, paused, pausedBefore, pauseStartedAt),
                  icon: Icon(paused.value ? Icons.play_arrow : Icons.pause),
                  label: Text(
                    paused.value
                        ? l10n.actionTimerResume
                        : l10n.actionTimerPause,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Material(
                color: colors.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(16),
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.check_circle, color: colors.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _conditionText(
                            l10n,
                            focus.definition.completionCondition.time,
                            focus.definition.completionCondition.text,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
          child: Column(
            children: <Widget>[
              if (error.value != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: 8),
                  child: Text(
                    error.value!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.error,
                    ),
                  ),
                ),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const ValueKey<String>('action-complete'),
                  onPressed: busy.value || focus.sessionId == null
                      ? null
                      : () => _complete(context, ref, busy, error),
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(l10n.actionComplete),
                ),
              ),
              TextButton(
                key: const ValueKey<String>('action-interrupt'),
                onPressed: busy.value || focus.sessionId == null
                    ? null
                    : () => _interrupt(context, ref, busy, error),
                child: Text(l10n.actionInterrupt),
              ),
              Text(
                l10n.actionReturnsHome,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _togglePause(
    WidgetRef ref,
    ValueNotifier<bool> paused,
    ValueNotifier<Duration> pausedBefore,
    ValueNotifier<DateTime?> pauseStartedAt,
  ) {
    final DateTime clock = ref.read(wallClockProvider)();
    if (paused.value) {
      final DateTime? started = pauseStartedAt.value;
      if (started != null) {
        final Duration extra = clock.difference(started);
        if (!extra.isNegative) {
          pausedBefore.value += extra;
        }
      }
      pauseStartedAt.value = null;
      paused.value = false;
      return;
    }
    pauseStartedAt.value = clock;
    paused.value = true;
  }

  DateTime _origin(Map<int, DateTime> startedAt, DateTime fallbackNow) {
    final int? sessionId = focus.sessionId;
    if (sessionId != null && startedAt.containsKey(sessionId)) {
      return startedAt[sessionId]!;
    }
    final ClockTime? time = focus.definition.startCondition.time;
    if (time != null) {
      final DateTime planned = wallClockToUtc(
        focus.scheduledOn,
        time,
        utcOffset,
      );
      if (!fallbackNow.toUtc().isBefore(planned)) {
        return planned;
      }
    }
    return fallbackNow;
  }

  String? _startedLabel(AppLocalizations l10n) {
    final ClockTime? time = focus.definition.startCondition.time;
    if (time != null) {
      return l10n.actionStartedAt(formatClock(time));
    }
    final String? text = focus.definition.startCondition.text;
    if (text == null || text.isEmpty) {
      return null;
    }
    return l10n.actionStartedAt(text);
  }

  Future<void> _complete(
    BuildContext context,
    WidgetRef ref,
    ValueNotifier<bool> busy,
    ValueNotifier<String?> error,
  ) async {
    await _run(context, ref, busy, error, () async {
      final DateTime now = ref.read(wallClockProvider)();
      await ref
          .read(executeSessionProvider)
          .complete(
            sessionId: focus.sessionId!,
            nowUtc: now.toUtc(),
            utcOffset: now.timeZoneOffset,
          );
      ref.invalidate(homeSnapshotProvider);
      if (context.mounted) {
        context.go('/home');
      }
    });
  }

  Future<void> _interrupt(
    BuildContext context,
    WidgetRef ref,
    ValueNotifier<bool> busy,
    ValueNotifier<String?> error,
  ) async {
    await _run(context, ref, busy, error, () async {
      await ref
          .read(executeSessionProvider)
          .interrupt(sessionId: focus.sessionId!);
      ref.invalidate(homeSnapshotProvider);
    });
  }

  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    ValueNotifier<bool> busy,
    ValueNotifier<String?> error,
    Future<void> Function() action,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    busy.value = true;
    error.value = null;
    await ref.read(runningTimerFeedbackProvider).stop();
    try {
      await action();
    } catch (_) {
      if (context.mounted) {
        error.value = l10n.actionCommandFailed;
      }
    } finally {
      busy.value = false;
    }
  }
}

class _LaterCard extends StatelessWidget {
  const _LaterCard({
    required this.item,
    required this.today,
    required this.l10n,
    required this.selected,
    required this.onTap,
  });

  final ActionOccurrence item;
  final CalendarDate today;
  final AppLocalizations l10n;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color foreground = selected
        ? colors.onPrimaryContainer
        : colors.onSurface;
    return Material(
      key: selected ? const ValueKey<String>('action-later-selected') : null,
      color: selected ? colors.primaryContainer : colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Semantics(
          selected: selected,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.event_outlined,
                  color: selected ? colors.onPrimaryContainer : colors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        item.definition.content,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: foreground,
                        ),
                      ),
                      Text(
                        _laterWhen(l10n, item, today),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: selected
                              ? colors.onPrimaryContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _SoftChip(label: l10n.actionPlanned),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  const _FactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: colors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                Text(value, style: theme.textTheme.bodyLarge),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SoftChip extends StatelessWidget {
  const _SoftChip({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 10, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 16, color: colors.onSecondaryContainer),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ElapsedRing extends StatelessWidget {
  const _ElapsedRing({
    required this.progress,
    required this.elapsed,
    required this.goal,
  });

  final double progress;
  final String elapsed;
  final String? goal;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    return SizedBox(
      width: 220,
      height: 220,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress,
          color: colors.primary,
          track: colors.surfaceContainerHighest,
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                elapsed,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (goal != null)
                Text(
                  goal!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.track,
  });

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = size.shortestSide / 2 - 10;
    final Paint base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final Paint arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, base);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0, 1),
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.track != track;
  }
}

String _subtitle(ActionOccurrence focus) {
  return focus.definition.place ?? '';
}

String _conditionText(AppLocalizations l10n, ClockTime? time, String? text) {
  if (time != null && text != null && text.isNotEmpty) {
    return l10n.actionTimeAndText(formatClock(time), text);
  }
  if (time != null) {
    return formatClock(time);
  }
  return text ?? '';
}

String? _remainingLabel({
  required AppLocalizations l10n,
  required DateTime now,
  required ActionOccurrence occurrence,
  required Duration utcOffset,
}) {
  final ClockTime? time = occurrence.definition.startCondition.time;
  if (time == null) {
    return null;
  }
  final DateTime start = wallClockToUtc(
    occurrence.scheduledOn,
    time,
    utcOffset,
  );
  final Duration remaining = start.difference(now.toUtc());
  if (remaining.inMinutes <= 0 && !remaining.isNegative) {
    return null;
  }
  if (!remaining.isNegative &&
      remaining.inSeconds > 0 &&
      remaining.inMinutes == 0) {
    return l10n.homeRemainingMinutes(1);
  }
  if (remaining.isNegative || remaining.inMinutes <= 0) {
    return null;
  }
  final int hours = remaining.inMinutes ~/ 60;
  final int minutes = remaining.inMinutes % 60;
  if (hours == 0) {
    return l10n.homeRemainingMinutes(minutes);
  }
  if (minutes == 0) {
    return l10n.homeRemainingHours(hours);
  }
  return l10n.homeRemainingHoursMinutes(hours, minutes);
}

List<ActionOccurrence> _displayQueue(
  ActionOccurrence focus,
  List<ActionOccurrence> later,
) {
  final List<ActionOccurrence> queue = <ActionOccurrence>[focus, ...later];
  queue.sort(_byDisplayOrder);
  return queue;
}

ActionOccurrence _selectedOccurrence({
  required List<ActionOccurrence> queue,
  required String? selectedSlot,
  required ActionOccurrence focus,
}) {
  if (selectedSlot != null) {
    for (final ActionOccurrence item in queue) {
      if (_slotKey(item) == selectedSlot) {
        return item;
      }
    }
  }
  for (final ActionOccurrence item in queue) {
    if (_slotKey(item) == _slotKey(focus)) {
      return item;
    }
  }
  return focus;
}

String _slotKey(ActionOccurrence item) {
  final CalendarDate date = item.scheduledOn;
  return '${item.sectionId}:${date.year}-${date.month}-${date.day}';
}

int _byDisplayOrder(ActionOccurrence left, ActionOccurrence right) {
  final int byDate = calendarDayNumber(
    left.scheduledOn,
  ).compareTo(calendarDayNumber(right.scheduledOn));
  if (byDate != 0) {
    return byDate;
  }
  final int byTime = _startMinute(left).compareTo(_startMinute(right));
  if (byTime != 0) {
    return byTime;
  }
  return left.mainTargetId.compareTo(right.mainTargetId);
}

int _startMinute(ActionOccurrence item) {
  final ClockTime? time = item.definition.startCondition.time;
  if (time == null) {
    return 24 * 60;
  }
  return time.minutesFromMidnight;
}

String _laterWhen(
  AppLocalizations l10n,
  ActionOccurrence item,
  CalendarDate today,
) {
  final String day = _relativeDay(l10n, item.scheduledOn, today);
  final ClockTime? time = item.definition.startCondition.time;
  final String when = time == null
      ? (item.definition.startCondition.text ?? day)
      : l10n.homeDayAndTime(day, formatClock(time));
  return '$when · ${l10n.setupIntervalEvery(item.intervalDays)}';
}

String _relativeDay(
  AppLocalizations l10n,
  CalendarDate scheduledOn,
  CalendarDate today,
) {
  if (scheduledOn == today) {
    return l10n.homeWhenToday;
  }
  if (scheduledOn == plusCalendarDays(today, 1)) {
    return l10n.homeWhenTomorrow;
  }
  return formatDate(scheduledOn);
}

/// 壁時計から着手時刻を引いたあと、止めていた時間を除く。
Duration activeElapsed({
  required DateTime now,
  required DateTime startedAt,
  required Duration pausedBefore,
  DateTime? pauseStartedAt,
}) {
  var paused = pausedBefore.isNegative ? Duration.zero : pausedBefore;
  if (pauseStartedAt != null) {
    final Duration current = now.difference(pauseStartedAt);
    if (!current.isNegative) {
      paused += current;
    }
  }
  final Duration active = now.difference(startedAt) - paused;
  if (active.isNegative) {
    return Duration.zero;
  }
  return active;
}

String _formatDuration(Duration duration) {
  final int hours = duration.inHours;
  final int minutes = duration.inMinutes.remainder(60);
  final int seconds = duration.inSeconds.remainder(60);
  final String mm = minutes.toString().padLeft(2, '0');
  final String ss = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    return '${hours.toString().padLeft(2, '0')}:$mm:$ss';
  }
  return '$mm:$ss';
}
