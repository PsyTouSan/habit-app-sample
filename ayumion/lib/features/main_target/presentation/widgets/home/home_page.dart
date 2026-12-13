import 'dart:async';

import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/presentation/widgets/home/home_target_menu.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/schedule_math.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

final Set<String> _loadedWeekdayLocales = <String>{};

/// メインターゲット一覧。達成割合は表示するだけで編集しない。
class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateTime now = ref.watch(wallClockProvider)();
    final AsyncValue<HomeSnapshot> snapshot = ref.watch(homeSnapshotProvider);

    return SafeArea(
      child: snapshot.when(
        data: (HomeSnapshot data) => _HomeBody(snapshot: data, now: now),
        error: (_, _) => _HomeMessage(
          message: l10n.setupLoadFailed,
          actionLabel: l10n.setupRetry,
          onRetry: () => ref.invalidate(homeSnapshotProvider),
        ),
        loading: () => const _HomeMessage(message: null),
      ),
    );
  }
}

class _HomeMessage extends StatelessWidget {
  const _HomeMessage({required this.message, this.actionLabel, this.onRetry});

  final String? message;
  final String? actionLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: message == null
          ? const CircularProgressIndicator()
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(message!),
                if (onRetry != null) ...<Widget>[
                  const SizedBox(height: 12),
                  TextButton(onPressed: onRetry, child: Text(actionLabel!)),
                ],
              ],
            ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody({required this.snapshot, required this.now});

  final HomeSnapshot snapshot;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final HomeBoard board = snapshot.board;
    final Locale locale = Localizations.localeOf(context);

    return ListView(
      key: const ValueKey<String>('home-page'),
      padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 20, 96),
      children: <Widget>[
        Text(
          l10n.homeHeaderDate(
            snapshot.today.month,
            snapshot.today.day,
            _weekdayLabel(locale, snapshot.today),
          ),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _greeting(l10n, board.greeting),
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        if (board.upcoming != null) ...<Widget>[
          const SizedBox(height: 20),
          _UpcomingCard(
            guide: board.upcoming!,
            today: snapshot.today,
            now: now,
            period: board.greeting,
          ),
        ],
        const SizedBox(height: 24),
        if (board.cards.isEmpty)
          Text(l10n.homePlaceholder)
        else ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.homeSectionTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                l10n.homeGoalCount(board.cards.length),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final HomeTargetCard card in board.cards)
            _TargetCard(
              card: card,
              target: _mainTarget(snapshot.targets, card.mainTargetId),
              today: snapshot.today,
            ),
        ],
      ],
    );
  }
}

class _UpcomingCard extends ConsumerWidget {
  const _UpcomingCard({
    required this.guide,
    required this.today,
    required this.now,
    required this.period,
  });

  final UpcomingActionGuide guide;
  final CalendarDate today;
  final DateTime now;
  final GreetingPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Color onCard = colors.onPrimary;

    return Material(
      color: colors.primary,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
        child: Row(
          children: <Widget>[
            DecoratedBox(
              decoration: BoxDecoration(
                color: Color.alphaBlend(
                  colors.shadow.withValues(alpha: 0.18),
                  colors.primary,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.directions_walk, color: onCard),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _upcomingLabel(l10n, period),
                    style: theme.textTheme.labelMedium?.copyWith(color: onCard),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    guide.actionName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: onCard,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _upcomingSchedule(
                      l10n: l10n,
                      now: now,
                      today: today,
                      guide: guide,
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(color: onCard),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: onCard,
                foregroundColor: colors.primary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: const StadiumBorder(),
                textStyle: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: () {
                ref
                    .read(actionFocusRequestProvider.notifier)
                    .show(guide.mainTargetId);
                context.go('/action');
              },
              child: Text(l10n.homeUpcomingOpen),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({
    required this.card,
    required this.target,
    required this.today,
  });

  final HomeTargetCard card;
  final MainTarget? target;
  final CalendarDate today;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final MainTarget? current = target;
    return Card(
      key: ValueKey<String>('home-target-${card.mainTargetId}'),
      margin: const EdgeInsetsDirectional.only(bottom: 14),
      elevation: 0,
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: Stack(
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => context.push('/home/${card.mainTargetId}'),
            child: Semantics(
              button: true,
              label: l10n.homeOpenTarget(card.vision),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Flexible(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                child: Text(
                                  l10n.homeStage(
                                    card.stage.value,
                                    card.stageCount,
                                  ),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _PercentRing(fraction: card.achievementRatio.fraction),
                        if (current != null) const SizedBox(width: 40),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      card.vision,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (card.currentSubTargetVision != null) ...<Widget>[
                      const SizedBox(height: 4),
                      Text(
                        l10n.homeCurrentSubTarget(card.currentSubTargetVision!),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _HomeChip(
                          icon: Icons.local_fire_department,
                          iconColor: colors.secondary,
                          label: l10n.homeStreakChip(
                            card.consecutiveCount.value,
                          ),
                        ),
                        _HomeChip(
                          icon: Icons.check,
                          iconColor: colors.primary,
                          label: l10n.homeAchievementChip(
                            card.achievementRatio.numerator,
                            card.achievementRatio.denominator,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          12,
                          10,
                          12,
                          10,
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.schedule,
                              size: 18,
                              color: colors.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.homeNextAction(
                                  _nextWhen(
                                    l10n: l10n,
                                    scheduledOn: card.nextScheduledOn,
                                    today: today,
                                    time: card.nextStartTime,
                                    text: card.nextStartText,
                                  ),
                                  card.nextActionName,
                                ),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onPrimaryContainer,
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
            ),
          ),
          if (current != null)
            PositionedDirectional(
              top: 4,
              end: 4,
              child: HomeTargetMenu(target: current),
            ),
        ],
      ),
    );
  }
}

MainTarget? _mainTarget(List<MainTarget> targets, int id) {
  for (final MainTarget target in targets) {
    if (target.id == id) {
      return target;
    }
  }
  return null;
}

class _PercentRing extends StatelessWidget {
  const _PercentRing({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final int percent = (fraction.clamp(0, 1) * 100).round();
    return SizedBox(
      width: 58,
      height: 58,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          ExcludeSemantics(
            child: CircularProgressIndicator(
              value: fraction.clamp(0, 1),
              strokeWidth: 5,
              strokeCap: StrokeCap.round,
              backgroundColor: colors.primary.withValues(alpha: 0.15),
              color: colors.primary,
            ),
          ),
          Text(
            l10n.homePercent(percent),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeChip extends StatelessWidget {
  const _HomeChip({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 12, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: iconColor),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

String _greeting(AppLocalizations l10n, GreetingPeriod period) {
  switch (period) {
    case GreetingPeriod.morning:
      return l10n.homeGreetingMorning;
    case GreetingPeriod.afternoon:
      return l10n.homeGreetingAfternoon;
    case GreetingPeriod.evening:
      return l10n.homeGreetingEvening;
  }
}

String _upcomingLabel(AppLocalizations l10n, GreetingPeriod period) {
  switch (period) {
    case GreetingPeriod.morning:
      return l10n.homeUpcomingMorning;
    case GreetingPeriod.afternoon:
      return l10n.homeUpcomingAfternoon;
    case GreetingPeriod.evening:
      return l10n.homeUpcomingEvening;
  }
}

String _weekdayLabel(Locale locale, CalendarDate date) {
  final String name = locale.toString();
  if (_loadedWeekdayLocales.add(name)) {
    unawaited(initializeDateFormatting(name));
  }
  return DateFormat.E(name).format(DateTime(date.year, date.month, date.day));
}

String _upcomingSchedule({
  required AppLocalizations l10n,
  required DateTime now,
  required CalendarDate today,
  required UpcomingActionGuide guide,
}) {
  final List<String> parts = <String>[];
  if (guide.scheduledOn != today) {
    parts.add(formatDate(guide.scheduledOn));
  }
  if (guide.startTime != null) {
    parts.add(formatClock(guide.startTime!));
  }
  if (guide.startText != null && guide.startText!.isNotEmpty) {
    parts.add(guide.startText!);
  }
  if (guide.startTime == null) {
    return parts.join(' · ');
  }
  final String when = parts.join(' ');
  final String? remaining = _remainingLabel(
    l10n: l10n,
    now: now,
    today: today,
    scheduledOn: guide.scheduledOn,
    time: guide.startTime,
  );
  if (remaining == null) {
    return l10n.homeUpcomingSchedule(when);
  }
  return l10n.homeUpcomingScheduleRemaining(when, remaining);
}

String? _remainingLabel({
  required AppLocalizations l10n,
  required DateTime now,
  required CalendarDate today,
  required CalendarDate scheduledOn,
  required ClockTime? time,
}) {
  if (time == null || scheduledOn != today) {
    return null;
  }
  final int delta = time.minutesFromMidnight - (now.hour * 60 + now.minute);
  if (delta <= 0) {
    return null;
  }
  final int hours = delta ~/ 60;
  final int minutes = delta % 60;
  if (hours == 0) {
    return l10n.homeRemainingMinutes(minutes);
  }
  if (minutes == 0) {
    return l10n.homeRemainingHours(hours);
  }
  return l10n.homeRemainingHoursMinutes(hours, minutes);
}

String _nextWhen({
  required AppLocalizations l10n,
  required CalendarDate scheduledOn,
  required CalendarDate today,
  required ClockTime? time,
  required String? text,
}) {
  if (time != null) {
    return l10n.homeDayAndTime(
      _relativeDay(l10n, scheduledOn, today),
      formatClock(time),
    );
  }
  if (text != null && text.isNotEmpty) {
    return text;
  }
  return _relativeDay(l10n, scheduledOn, today);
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
