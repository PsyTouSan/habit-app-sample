import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/application/setup_input.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/day_donut.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/schedule_math.dart';
import 'package:ayumion/shared/domain/scheduled_action_status.dart';
import 'package:flutter/material.dart';

/// 月の達成カレンダーと、選択した日の一覧。
class DetailCalendarPanel extends StatelessWidget {
  const DetailCalendarPanel({
    required this.month,
    required this.selected,
    required this.today,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelect,
    required this.onOpen,
    this.showTargetName = false,
    super.key,
  });

  final DetailMonth month;
  final CalendarDate selected;
  final CalendarDate today;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<CalendarDate> onSelect;
  final ValueChanged<DayActionRow> onOpen;
  final bool showTargetName;

  @override
  Widget build(BuildContext context) {
    final DayProgress day = month.days[selected.day - 1];
    return _HistoryCalendar(
      month: month,
      day: day,
      selected: selected,
      today: today,
      showTargetName: showTargetName,
      onPreviousMonth: onPreviousMonth,
      onNextMonth: onNextMonth,
      onSelect: onSelect,
      onOpen: onOpen,
    );
  }
}

/// 月は全週を一度に見せ、凡例は選択日に1件、一覧だけがスクロールする。
class _HistoryCalendar extends StatelessWidget {
  const _HistoryCalendar({
    required this.month,
    required this.day,
    required this.selected,
    required this.today,
    required this.showTargetName,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelect,
    required this.onOpen,
  });

  final DetailMonth month;
  final DayProgress day;
  final CalendarDate selected;
  final CalendarDate today;
  final bool showTargetName;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<CalendarDate> onSelect;
  final ValueChanged<DayActionRow> onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final int skip = DateUtils.firstDayOffset(
      month.year,
      month.month,
      localizations,
    );
    final int weeks = ((skip + month.days.length) / 7).ceil();
    return CustomMultiChildLayout(
      delegate: _HistoryCalendarDelegate(weeks: weeks),
      children: <Widget>[
        LayoutId(
          id: _HistorySlot.header,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _MonthHeader(
                  year: month.year,
                  month: month.month,
                  onPrevious: onPreviousMonth,
                  onNext: onNextMonth,
                ),
                const SizedBox(height: 8),
                const _WeekdayRow(),
              ],
            ),
          ),
        ),
        LayoutId(
          id: _HistorySlot.grid,
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
            child: _MonthGrid(
              month: month,
              selected: selected,
              onSelect: onSelect,
            ),
          ),
        ),
        LayoutId(
          id: _HistorySlot.heading,
          child: _DayHeading(day: day),
        ),
        LayoutId(
          id: _HistorySlot.legend,
          child: _SelectedDayLegend(day: day),
        ),
        LayoutId(
          id: _HistorySlot.list,
          child: _DayActionList(
            day: day,
            today: today,
            showTargetName: showTargetName,
            onOpen: onOpen,
            emptyLabel: l10n.detailNoActions,
          ),
        ),
      ],
    );
  }
}

enum _HistorySlot { header, grid, heading, legend, list }

/// 見出しと凡例の実寸を先に取り、残りを月グリッドとリストに分ける。
class _HistoryCalendarDelegate extends MultiChildLayoutDelegate {
  _HistoryCalendarDelegate({required this.weeks});

  final int weeks;

  static const double _preferredRowHeight = 48;
  static const double _minimumRowHeight = 28;
  static const double _minimumListHeight = 120;

  @override
  void performLayout(Size size) {
    final BoxConstraints fullWidth = BoxConstraints(
      minWidth: size.width,
      maxWidth: size.width,
    );
    final Size headerSize = layoutChild(_HistorySlot.header, fullWidth);
    final Size headingSize = layoutChild(_HistorySlot.heading, fullWidth);
    final Size legendSize = layoutChild(_HistorySlot.legend, fullWidth);
    final double chrome =
        headerSize.height + headingSize.height + legendSize.height;
    final double room = size.height > chrome ? size.height - chrome : 0;
    final double preferred = weeks * _preferredRowHeight;
    final double minimum = weeks * _minimumRowHeight;
    double gridHeight = preferred;
    if (room - preferred < _minimumListHeight) {
      final double afterList = room - _minimumListHeight;
      gridHeight = afterList > minimum ? afterList : minimum;
    }
    if (gridHeight > room) {
      gridHeight = room;
    }
    final double listHeight = room - gridHeight;

    var y = 0.0;
    positionChild(_HistorySlot.header, Offset(0, y));
    y += headerSize.height;
    final Size gridSize = layoutChild(
      _HistorySlot.grid,
      BoxConstraints.tight(Size(size.width, gridHeight)),
    );
    positionChild(_HistorySlot.grid, Offset(0, y));
    y += gridSize.height;
    positionChild(_HistorySlot.heading, Offset(0, y));
    y += headingSize.height;
    positionChild(_HistorySlot.legend, Offset(0, y));
    y += legendSize.height;
    layoutChild(
      _HistorySlot.list,
      BoxConstraints.tight(Size(size.width, listHeight)),
    );
    positionChild(_HistorySlot.list, Offset(0, y));
  }

  @override
  bool shouldRelayout(covariant _HistoryCalendarDelegate oldDelegate) {
    return oldDelegate.weeks != weeks;
  }
}

class _SelectedDayLegend extends StatelessWidget {
  const _SelectedDayLegend({required this.day});

  final DayProgress day;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final _DayLegend legend = _legendFor(day, l10n);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: _LegendItem(
          key: const ValueKey<String>('calendar-selected-legend'),
          completed: legend.completed,
          scheduled: legend.scheduled,
          label: legend.label,
        ),
      ),
    );
  }
}

class _DayLegend {
  const _DayLegend({
    required this.completed,
    required this.scheduled,
    required this.label,
  });

  final int completed;
  final int scheduled;
  final String label;
}

_DayLegend _legendFor(DayProgress day, AppLocalizations l10n) {
  if (day.scheduled <= 0) {
    return _DayLegend(
      completed: 0,
      scheduled: 0,
      label: l10n.calendarLegendNone,
    );
  }
  if (day.completed >= day.scheduled) {
    return _DayLegend(
      completed: 1,
      scheduled: 1,
      label: l10n.calendarLegendComplete,
    );
  }
  if (day.completed <= 0) {
    return _DayLegend(
      completed: 0,
      scheduled: 1,
      label: l10n.detailStatusIncomplete,
    );
  }
  return _DayLegend(
    completed: 1,
    scheduled: 2,
    label: l10n.calendarLegendPartial,
  );
}

class _DayActionList extends StatelessWidget {
  const _DayActionList({
    required this.day,
    required this.today,
    required this.showTargetName,
    required this.onOpen,
    required this.emptyLabel,
  });

  final DayProgress day;
  final CalendarDate today;
  final bool showTargetName;
  final ValueChanged<DayActionRow> onOpen;
  final String emptyLabel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxHeight < 1) {
          return const SizedBox.shrink();
        }
        if (day.actions.isEmpty) {
          return Center(child: Text(emptyLabel));
        }
        return ListView.separated(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
          itemCount: day.actions.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (BuildContext context, int index) {
            final DayActionRow action = day.actions[index];
            return _DayActionTile(
              action: action,
              today: today,
              showTargetName: showTargetName,
              onOpen: () => onOpen(action),
            );
          },
        );
      },
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.year,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final int year;
  final int month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String title = MaterialLocalizations.of(
      context,
    ).formatMonthYear(DateTime(year, month));
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: l10n.detailPreviousMonth,
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l10n.detailNextMonth,
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  const _WeekdayRow();

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final int first = localizations.firstDayOfWeekIndex;
    return Row(
      children: <Widget>[
        for (var index = 0; index < 7; index++)
          Expanded(
            child: Text(
              localizations.narrowWeekdays[(first + index) % 7],
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
      ],
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    super.key,
    required this.completed,
    required this.scheduled,
    required this.label,
  });

  final int completed;
  final int scheduled;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        DayDonut(completed: completed, scheduled: scheduled),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.onSelect,
  });

  final DetailMonth month;
  final CalendarDate selected;
  final ValueChanged<CalendarDate> onSelect;

  @override
  Widget build(BuildContext context) {
    final MaterialLocalizations localizations = MaterialLocalizations.of(
      context,
    );
    final int skip = DateUtils.firstDayOffset(
      month.year,
      month.month,
      localizations,
    );
    return _FittedMonthRows(
      month: month,
      selected: selected,
      onSelect: onSelect,
      skip: skip,
    );
  }
}

/// 与えられた高さに週数を均等に並べ、スクロールしない。
class _FittedMonthRows extends StatelessWidget {
  const _FittedMonthRows({
    required this.month,
    required this.selected,
    required this.onSelect,
    required this.skip,
  });

  final DetailMonth month;
  final CalendarDate selected;
  final ValueChanged<CalendarDate> onSelect;
  final int skip;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        if (constraints.maxHeight < 1) {
          return const SizedBox.shrink();
        }
        final int weeks = ((skip + month.days.length) / 7).ceil();
        return Column(
          children: <Widget>[
            for (var week = 0; week < weeks; week++)
              Expanded(
                child: Row(
                  children: <Widget>[
                    for (var column = 0; column < 7; column++)
                      Expanded(child: _cellAt(week * 7 + column)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _cellAt(int index) {
    if (index < skip || index >= skip + month.days.length) {
      return const SizedBox.expand();
    }
    final DayProgress day = month.days[index - skip];
    return _CalendarDayCell(
      day: day,
      selected: day.date == selected,
      onSelect: onSelect,
      scaleToFit: true,
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.day,
    required this.selected,
    required this.onSelect,
    this.scaleToFit = false,
  });

  final DayProgress day;
  final bool selected;
  final ValueChanged<CalendarDate> onSelect;
  final bool scaleToFit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final Widget contents = Padding(
      padding: const EdgeInsetsDirectional.all(2),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: scaleToFit ? MainAxisSize.min : MainAxisSize.max,
        children: <Widget>[
          Text(
            '${day.date.day}',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 2),
          DayDonut(completed: day.completed, scheduled: day.scheduled),
        ],
      ),
    );
    return Material(
      type: selected ? MaterialType.canvas : MaterialType.transparency,
      color: selected ? colors.primaryContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: selected ? BorderSide(color: colors.primary) : BorderSide.none,
      ),
      child: InkWell(
        key: ValueKey<String>('detail-day-${day.date.day}'),
        onTap: () => onSelect(day.date),
        borderRadius: BorderRadius.circular(8),
        child: scaleToFit
            ? FittedBox(fit: BoxFit.scaleDown, child: contents)
            : contents,
      ),
    );
  }
}

class _DayHeading extends StatelessWidget {
  const _DayHeading({required this.day});

  final DayProgress day;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String title = MaterialLocalizations.of(
      context,
    ).formatFullDate(DateTime(day.date.year, day.date.month, day.date.day));
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleSmall),
          ),
          if (day.scheduled > 0)
            Text(
              l10n.calendarDaySummary(day.completed, day.scheduled),
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
        ],
      ),
    );
  }
}

class _DayActionTile extends StatelessWidget {
  const _DayActionTile({
    required this.action,
    required this.today,
    required this.showTargetName,
    required this.onOpen,
  });

  final DayActionRow action;
  final CalendarDate today;
  final bool showTargetName;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool canRecord =
        action.status != ScheduledActionStatus.completed &&
        calendarDayNumber(action.executedOn) <= calendarDayNumber(today);
    return Card(
      elevation: 0,
      color: colors.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: InkWell(
        key: ValueKey<String>(_actionKey(action)),
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
          child: Row(
            children: <Widget>[
              Icon(_statusIcon(action.status), color: colors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(action.name),
                    if (showTargetName)
                      Text(
                        action.mainTargetVision,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    Text(
                      _statusLabel(l10n, action.status),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (_scheduleLine(l10n, action).isNotEmpty)
                      Text(
                        _scheduleLine(l10n, action),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
              if (canRecord)
                TextButton(
                  onPressed: onOpen,
                  child: Text(l10n.reviewRecordButton),
                )
              else
                _StatusChip(label: _statusLabel(l10n, action.status)),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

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
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(color: colors.onPrimaryContainer),
      ),
    );
  }
}

String _actionKey(DayActionRow action) {
  final CalendarDate date = action.executedOn;
  return 'day-action-${action.mainTargetId}-${action.sectionId}-'
      '${date.year}-${date.month}-${date.day}';
}

IconData _statusIcon(ScheduledActionStatus status) {
  switch (status) {
    case ScheduledActionStatus.completed:
      return Icons.check_circle_outline;
    case ScheduledActionStatus.started:
      return Icons.play_circle_outline;
    case ScheduledActionStatus.incomplete:
      return Icons.radio_button_unchecked;
  }
}

String _statusLabel(AppLocalizations l10n, ScheduledActionStatus status) {
  switch (status) {
    case ScheduledActionStatus.completed:
      return l10n.detailStatusCompleted;
    case ScheduledActionStatus.started:
      return l10n.detailStatusStarted;
    case ScheduledActionStatus.incomplete:
      return l10n.detailStatusIncomplete;
  }
}

String _scheduleLine(AppLocalizations l10n, DayActionRow action) {
  final String when = _startLabel(l10n, action);
  if (when.isEmpty) {
    return '';
  }
  if (action.status == ScheduledActionStatus.completed) {
    return l10n.calendarDoneAt(when);
  }
  return l10n.calendarPlannedAt(when);
}

String _startLabel(AppLocalizations l10n, DayActionRow action) {
  final String? text = action.startText;
  if (action.startTime != null && text != null && text.isNotEmpty) {
    return l10n.actionTimeAndText(formatClock(action.startTime!), text);
  }
  if (action.startTime != null) {
    return formatClock(action.startTime!);
  }
  if (text != null && text.isNotEmpty) {
    return text;
  }
  return '';
}
