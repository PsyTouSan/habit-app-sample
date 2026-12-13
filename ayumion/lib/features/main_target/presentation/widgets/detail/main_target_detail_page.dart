import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/presentation/widgets/calendar/occurrence_review_sheet.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/detail_calendar_panel.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/detail_target_list.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 達成カレンダーと現在状況のタブ。日の一覧から振り返りを開く。
class MainTargetDetailPage extends HookConsumerWidget {
  const MainTargetDetailPage({required this.mainTargetId, super.key});

  final int mainTargetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AsyncValue<HomeSnapshot> snapshot = ref.watch(homeSnapshotProvider);
    return snapshot.when(
      data: (HomeSnapshot data) {
        MainTarget? target;
        for (final MainTarget item in data.targets) {
          if (item.id == mainTargetId) {
            target = item;
            break;
          }
        }
        if (target == null) {
          return _DetailScaffold(
            title: l10n.detailMissing,
            body: Center(child: Text(l10n.detailMissing)),
          );
        }
        return _DetailBody(snapshot: data, target: target);
      },
      error: (_, _) => _DetailScaffold(
        title: l10n.setupLoadFailed,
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
      loading: () => _DetailScaffold(
        title: l10n.setupLoading,
        body: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _DetailScaffold extends StatelessWidget {
  const _DetailScaffold({required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const BackButtonIcon(),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: body,
    );
  }
}

class _DetailBody extends HookWidget {
  const _DetailBody({required this.snapshot, required this.target});

  final HomeSnapshot snapshot;
  final MainTarget target;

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
      () => const HomeBoardBuilder().monthOf(
        target: target,
        sessions: snapshot.sessions,
        year: month.value.year,
        month: month.value.month,
      ),
      <Object?>[target, snapshot.sessions, month.value],
    );
    final List<SubTargetRow> rows = useMemoized(
      () => const HomeBoardBuilder().subTargetRows(target),
      <Object?>[target],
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

    return DefaultTabController(
      length: 2,
      child: _DetailScaffold(
        title: target.vision,
        body: Column(
          children: <Widget>[
            TabBar(
              tabs: <Widget>[
                Tab(text: l10n.detailCalendarTab),
                Tab(text: l10n.detailSubTargetsTab),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: <Widget>[
                  DetailCalendarPanel(
                    month: days,
                    selected: selected.value,
                    today: snapshot.today,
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
                  DetailTargetList(
                    rows: rows,
                    onOpen: (SubTargetRow row) {
                      context.push('/action/edit/${target.id}/${row.actionId}');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
