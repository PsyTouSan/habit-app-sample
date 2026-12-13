import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/presentation/widgets/calendar/occurrence_review_sheet.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/detail_calendar_panel.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 全メインターゲットの月カレンダー。選択した日の一覧から振り返りを開く。
class CalendarPage extends HookConsumerWidget {
  const CalendarPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<HomeSnapshot> snapshot = ref.watch(homeSnapshotProvider);
    return snapshot.when(
      data: (HomeSnapshot data) => _CalendarMonth(snapshot: data),
      error: (_, _) => _CalendarScaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(l10n.setupLoadFailed),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => ref.invalidate(homeSnapshotProvider),
                child: Text(l10n.setupRetry),
              ),
            ],
          ),
        ),
      ),
      loading: () => const _CalendarScaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _CalendarScaffold extends StatelessWidget {
  const _CalendarScaffold({required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(key: const ValueKey<String>('calendar-page'), body: body);
  }
}

class _CalendarMonth extends HookWidget {
  const _CalendarMonth({required this.snapshot});

  final HomeSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ValueNotifier<CalendarDate> month = useState(
      CalendarDate(
        year: snapshot.today.year,
        month: snapshot.today.month,
        day: 1,
      ),
    );
    final ValueNotifier<CalendarDate> selected = useState(snapshot.today);
    final DetailMonth days = useMemoized(
      () => const HomeBoardBuilder().calendarMonth(
        targets: snapshot.targets,
        sessions: snapshot.sessions,
        year: month.value.year,
        month: month.value.month,
      ),
      <Object?>[snapshot.targets, snapshot.sessions, month.value],
    );

    void shiftMonth(int delta) {
      final DateTime next = DateTime.utc(
        month.value.year,
        month.value.month + delta,
      );
      final int last = DateUtils.getDaysInMonth(next.year, next.month);
      final int day = selected.value.day > last ? last : selected.value.day;
      month.value = CalendarDate(year: next.year, month: next.month, day: 1);
      selected.value = CalendarDate(
        year: next.year,
        month: next.month,
        day: day,
      );
    }

    return _CalendarScaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
              child: Text(
                l10n.calendarHistoryTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: DetailCalendarPanel(
                month: days,
                selected: selected.value,
                today: snapshot.today,
                showTargetName: true,
                onPreviousMonth: () => shiftMonth(-1),
                onNextMonth: () => shiftMonth(1),
                onSelect: (CalendarDate date) => selected.value = date,
                onOpen: (DayActionRow action) {
                  showOccurrenceReviewSheet(
                    context: context,
                    action: action,
                    today: snapshot.today,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
