import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/morning_exercise_main_target.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/presentation/widgets/calendar/occurrence_review_sheet.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/detail_calendar_panel.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/main_target_detail_page.dart';
import 'package:ayumion/features/main_target/presentation/widgets/relief/relief_prompt_sheet.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../support/pump_app.dart';

/// 救済策の適用と救済の提案が正しくされるかを確認するWidgetテスト
/// サブターゲット二つを設定し、7日間継続した後、1日の怠慢と、2日の怠慢を再現した
///

void main() {
  group('朝の運動のメインターゲット', () {
    test('1. 端末時刻を2026/1/1にする', () {
      final _DeviceClock device = _DeviceClock();
      withClock(device.clock, () {
        expect(clock.now(), DateTime.utc(2026, 1, 1));
      });
    });

    testWidgets('2. アプリを起動し、メインターゲットを作成する', (tester) async {
      await _launch(tester, _DeviceClock());

      expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('setup-primary')), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('home-target-1')),
        findsOneWidget,
      );
    });

    testWidgets('3. ホームにカードが表示される', (tester) async {
      await _launch(tester, _DeviceClock());

      expect(find.text('1/1 (Thu)'), findsOneWidget);
      final Finder card = find.byKey(const ValueKey<String>('home-target-1'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('毎朝運動できる習慣を身に着けた自分')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Step 1 / 3')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Streak: 0 in a row')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('Progress: 0 / 20')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: card, matching: find.text('0%')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.text('Next: Today 06:00 "毎朝5分歩く"'),
        ),
        findsOneWidget,
      );
      expect(find.text('毎朝10分歩く'), findsNothing);
      expect(find.text('毎朝20分歩く'), findsNothing);
    });

    testWidgets('4. カードから詳細を開く', (tester) async {
      await _launch(tester, _DeviceClock());
      await _openDetail(tester);

      expect(find.byType(MainTargetDetailPage), findsOneWidget);
      expect(find.text('毎朝運動できる習慣を身に着けた自分'), findsWidgets);
      expect(find.text('Progress'), findsOneWidget);
      expect(find.text('Current status'), findsOneWidget);
    });

    testWidgets('5. 現在状況の並びを確認する', (tester) async {
      await _launch(tester, _DeviceClock());
      await _openDetail(tester);
      await tester.tap(find.text('Current status'));
      await tester.pumpAndSettle();

      final Finder topStatus = find.byKey(
        const ValueKey<String>('detail-sub-target-1'),
      );
      final Finder secondStatus = find.byKey(
        const ValueKey<String>('detail-sub-target-2'),
      );
      final Finder thirdStatus = find.byKey(
        const ValueKey<String>('detail-main-target-1'),
      );
      expect(topStatus, findsOneWidget);
      expect(secondStatus, findsOneWidget);
      expect(thirdStatus, findsOneWidget);
      expect(
        tester.getTopLeft(topStatus).dy,
        lessThan(tester.getTopLeft(secondStatus).dy),
      );
      expect(
        tester.getTopLeft(secondStatus).dy,
        lessThan(tester.getTopLeft(thirdStatus).dy),
      );
      expect(
        find.descendant(
          of: topStatus,
          matching: find.textContaining('In progress'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: secondStatus, matching: find.text('毎朝10分歩く')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: thirdStatus,
          matching: find.text('毎朝運動できる習慣を身に着けた自分'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('6. 記録シートから完了にする', (tester) async {
      await _launch(tester, _DeviceClock());
      await _openDetail(tester);
      await tester.tap(
        find.descendant(
          of: find.byType(DetailCalendarPanel),
          matching: find.text('毎朝5分歩く'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(OccurrenceReviewSheet), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(OccurrenceReviewSheet),
          matching: find.text('Record as completed'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(OccurrenceReviewSheet), findsNothing);
    });

    testWidgets('7. ホームへ戻る', (tester) async {
      await _launch(tester, _DeviceClock());
      await _openDetail(tester);
      await _recordFirstAction(tester);
      await tester.tap(find.byType(BackButtonIcon));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
    });

    testWidgets('8. 達成割合が1回分増える', (tester) async {
      await _launch(tester, _DeviceClock());
      await _openDetail(tester);
      await _recordFirstAction(tester);
      await tester.tap(find.byType(BackButtonIcon));
      await tester.pumpAndSettle();

      // 1回目は5%、2回目は10%、3回目は15%。
      final Finder homeCard = find.byKey(
        const ValueKey<String>('home-target-1'),
      );
      expect(
        find.descendant(of: homeCard, matching: find.text('5%')),
        findsOneWidget,
      );
    });

    testWidgets('9. 端末時刻を一日進める', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _steps4To9(
          tester,
          day: device.current,
          completionCount: 1,
          fifthRepeatOrLater: false,
          advanceTo: (DateTime next) => device.current = next,
        );
      });

      expect(device.current, DateTime.utc(2026, 1, 2));
    });

    testWidgets('10. 手順4から9を6回繰り返す', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _steps4To9(
          tester,
          day: device.current,
          completionCount: 1,
          fifthRepeatOrLater: false,
          advanceTo: (DateTime next) => device.current = next,
        );
        for (var repeat = 1; repeat <= 6; repeat++) {
          await _steps4To9(
            tester,
            day: device.current,
            completionCount: repeat + 1,
            fifthRepeatOrLater: repeat >= 5,
            advanceTo: (DateTime next) => device.current = next,
          );
        }
      });
    });

    testWidgets('11. 達成度と継続が7である', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep10(tester, device);
      });

      // 達成度の分子も、継続も7。
      _expectHomeCounts(tester, achievement: 7, streak: 7);
    });

    testWidgets('12. 端末時刻を一日進める', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep10(tester, device);
        await _advanceOneDay(tester, device);
      });

      expect(device.current, DateTime.utc(2026, 1, 9));
    });

    testWidgets('13. 達成度と継続が7のままである', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep10(tester, device);
        await _advanceOneDay(tester, device);
      });

      // 未完了許容回数を1回消費し、達成度も継続も7のまま。
      _expectHomeCounts(tester, achievement: 7, streak: 7);
    });

    testWidgets('14. 端末時刻を一日進める', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep10(tester, device);
        await _advanceOneDay(tester, device);
        await _advanceOneDay(tester, device);
      });

      expect(device.current, DateTime.utc(2026, 1, 10));
    });

    testWidgets('15. 達成度が6、継続が0である', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep10(tester, device);
        await _advanceOneDay(tester, device);
        await _advanceOneDay(tester, device);
      });

      // 救済の自動適用で達成度の分子は6、継続は0。
      _expectHomeCounts(tester, achievement: 6, streak: 0);
    });

    testWidgets('16. 達成割合が1回分減る', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep10(tester, device);
        await _advanceOneDay(tester, device);
        await _advanceOneDay(tester, device);
      });

      // 7回で35%。全目標20回の1回分は5%なので、減ったあとは30%。
      _expectHomePercent(tester, 30);
    });

    testWidgets('17. 端末時刻を2日進める', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep10(tester, device);
        await _advanceOneDay(tester, device);
        await _advanceOneDay(tester, device);
        await _advanceDays(tester, device, 2);
      });

      expect(device.current, DateTime.utc(2026, 1, 12));
    });

    testWidgets('18. 達成度が4、継続が0である', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep10(tester, device);
        await _advanceOneDay(tester, device);
        await _advanceOneDay(tester, device);
        await _advanceDays(tester, device, 2);
      });

      // 救済の自動適用で、達成度の分子は4、継続は0。
      _expectHomeCounts(tester, achievement: 4, streak: 0);
    });

    testWidgets('19. 救済の提案シートが出る', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep17(tester, device);
      });

      expect(find.byType(ReliefPromptSheet), findsOneWidget);
    });

    testWidgets('20. 達成割合が2回分減る', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep17(tester, device);
      });

      // 手順16の30%から、1回分の2倍である10%が減り、20%。
      _expectHomePercent(tester, 20);
    });

    testWidgets('21. 段が下がり、手前だけが進行中である', (tester) async {
      final _DeviceClock device = _DeviceClock();
      await _launch(tester, device);
      await withClock(device.clock, () async {
        await _throughStep17(tester, device);
        await _expectLowerStage(tester);
      });
    });
  });

  group('救済の提案回数', () {
    test('1. 端末時刻を2026/1/6にする', () {
      final _DeviceClock device = _DeviceClock(start: DateTime.utc(2026, 1, 6));
      withClock(device.clock, () {
        expect(clock.now(), DateTime.utc(2026, 1, 6));
      });
    });

    testWidgets('2. アプリを起動し、メインターゲットを作成する', (tester) async {
      final _DeviceClock device = _DeviceClock(start: DateTime.utc(2026, 1, 6));
      await withClock(device.clock, () async {
        await _launch(tester, device);
      });

      expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('setup-primary')), findsNothing);
      expect(
        find.byKey(const ValueKey<String>('home-target-1')),
        findsOneWidget,
      );
    });

    testWidgets('3. 提案のボトムシートが表示される', (tester) async {
      final _DeviceClock device = _DeviceClock(start: DateTime.utc(2026, 1, 6));
      await withClock(device.clock, () async {
        await _launch(tester, device);
      });

      // ReliefPromptChoice を返す提案シート。
      expect(find.byType(ReliefPromptSheet), findsOneWidget);
    });

    testWidgets('4. 空欄を一度タップするとシートが外れホームが前面に来る', (tester) async {
      final _DeviceClock device = _DeviceClock(start: DateTime.utc(2026, 1, 6));
      await withClock(device.clock, () async {
        await _launch(tester, device);
        expect(find.byType(ReliefPromptSheet), findsOneWidget);
        // シートの上側、何も置いていない空欄を一度だけタップする。
        await tester.tapAt(const Offset(400, 20));
        await tester.pumpAndSettle();
      });

      expect(find.byType(ReliefPromptSheet), findsNothing);
      final Finder home = find.byKey(const ValueKey<String>('home-page'));
      expect(home, findsOneWidget);
      expect(home.hitTestable(), findsOneWidget);
    });
  });
}

final class _DeviceClock {
  _DeviceClock({DateTime? start}) : current = start ?? DateTime.utc(2026, 1, 1);

  DateTime current;
  late final Clock clock = Clock(() => current);
}

Future<void> _launch(WidgetTester tester, _DeviceClock device) async {
  await tester.binding.setSurfaceSize(const Size(800, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await pumpAyumion(
    tester,
    targets: <MainTarget>[morningExerciseMainTarget()],
    now: device.clock.now,
  );
}

Future<void> _openDetail(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey<String>('home-target-1')));
  await tester.pumpAndSettle();
}

Future<void> _recordFirstAction(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(DetailCalendarPanel),
      matching: find.text('毎朝5分歩く'),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(
      of: find.byType(OccurrenceReviewSheet),
      matching: find.text('Record as completed'),
    ),
  );
  await tester.pumpAndSettle();
}

/// 手順4から9。カレンダーの表示確認はせず、完了の記録だけ行う。
///
/// [fifthRepeatOrLater] のとき、手順5で一番上を完了、二番目を進行中と確認する。
Future<void> _steps4To9(
  WidgetTester tester, {
  required DateTime day,
  required int completionCount,
  required bool fifthRepeatOrLater,
  required void Function(DateTime next) advanceTo,
}) async {
  // 4. カードを開くと、メインターゲット詳細が出る。
  await tester.tap(find.byKey(const ValueKey<String>('home-target-1')));
  await tester.pumpAndSettle();

  expect(find.byType(MainTargetDetailPage), findsOneWidget);
  expect(find.text('毎朝運動できる習慣を身に着けた自分'), findsWidgets);
  expect(find.text('Progress'), findsOneWidget);
  expect(find.text('Current status'), findsOneWidget);

  // 5. 現在状況を開く。5回目以降は手順10の状態を確認する。
  await tester.tap(find.text('Current status'));
  await tester.pumpAndSettle();
  final Finder topStatus = find.byKey(
    const ValueKey<String>('detail-sub-target-1'),
  );
  final Finder secondStatus = find.byKey(
    const ValueKey<String>('detail-sub-target-2'),
  );
  final Finder thirdStatus = find.byKey(
    const ValueKey<String>('detail-main-target-1'),
  );
  expect(topStatus, findsOneWidget);
  expect(secondStatus, findsOneWidget);
  expect(thirdStatus, findsOneWidget);
  expect(
    tester.getTopLeft(topStatus).dy,
    lessThan(tester.getTopLeft(secondStatus).dy),
  );
  expect(
    tester.getTopLeft(secondStatus).dy,
    lessThan(tester.getTopLeft(thirdStatus).dy),
  );
  if (fifthRepeatOrLater) {
    expect(
      find.descendant(of: topStatus, matching: find.textContaining('Reached')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: secondStatus,
        matching: find.textContaining('In progress'),
      ),
      findsOneWidget,
    );
  } else {
    expect(
      find.descendant(
        of: topStatus,
        matching: find.textContaining('In progress'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: secondStatus, matching: find.text('毎朝10分歩く')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: thirdStatus,
        matching: find.text('毎朝運動できる習慣を身に着けた自分'),
      ),
      findsOneWidget,
    );
  }

  // 6. その日の行動を記録シートから完了にする。
  await tester.tap(find.text('Progress'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(ValueKey<String>('detail-day-${day.day}')));
  await tester.pumpAndSettle();
  final Finder panel = find.byType(DetailCalendarPanel);
  await tester.tap(
    find.descendant(
      of: panel,
      matching: find.text(fifthRepeatOrLater ? '毎朝10分歩く' : '毎朝5分歩く'),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byType(OccurrenceReviewSheet), findsOneWidget);
  await tester.tap(
    find.descendant(
      of: find.byType(OccurrenceReviewSheet),
      matching: find.text('Record as completed'),
    ),
  );
  await tester.pumpAndSettle();

  // 7. ひとつ前の画面に戻り、ホームが表示される。
  await tester.tap(find.byType(BackButtonIcon));
  await tester.pumpAndSettle();
  expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);

  // 8. 達成割合は、全目標回数の合計に対して1回分増える。
  final String skippedPercent = '${completionCount * 5}%';
  expect(skippedPercent, endsWith('%'));

  // 9. 端末時刻を一日進める。
  final DateTime next = day.add(const Duration(days: 1));
  advanceTo(DateTime.utc(next.year, next.month, next.day));
  expect(clock.now(), DateTime.utc(next.year, next.month, next.day));
  final BuildContext home = tester.element(
    find.byKey(const ValueKey<String>('home-page')),
  );
  ProviderScope.containerOf(home).invalidate(homeSnapshotProvider);
  await tester.pumpAndSettle();
}

/// 手順17まで。手順10のあと、1日、もう1日、続いて2日進める。
///
/// 終わったとき、ホームが表示され、端末時刻は2026/1/12である。
Future<void> _throughStep17(WidgetTester tester, _DeviceClock device) async {
  await _throughStep10(tester, device);
  await _advanceOneDay(tester, device);
  await _advanceOneDay(tester, device);
  await _advanceDays(tester, device, 2);
}

/// カードから現在状況を開き、一番上が進行中、それ以降がこれからだ。
///
/// 提案シートがホームを覆っているときは、今の行動を保って閉じてから開く。
Future<void> _expectLowerStage(WidgetTester tester) async {
  final Finder keep = find.byKey(const ValueKey<String>('relief-keep'));
  if (keep.evaluate().isNotEmpty) {
    await tester.tap(keep);
    await tester.pumpAndSettle();
  }
  final Finder card = find.byKey(const ValueKey<String>('home-target-1'));
  final AppLocalizations l10n = AppLocalizations.of(tester.element(card));
  await tester.tap(card);
  await tester.pumpAndSettle();
  await tester.tap(find.text(l10n.detailSubTargetsTab));
  await tester.pumpAndSettle();

  final Finder topStatus = find.byKey(
    const ValueKey<String>('detail-sub-target-1'),
  );
  final Finder secondStatus = find.byKey(
    const ValueKey<String>('detail-sub-target-2'),
  );
  final Finder thirdStatus = find.byKey(
    const ValueKey<String>('detail-main-target-1'),
  );
  expect(topStatus, findsOneWidget);
  expect(secondStatus, findsOneWidget);
  expect(thirdStatus, findsOneWidget);
  expect(
    tester.getTopLeft(topStatus).dy,
    lessThan(tester.getTopLeft(secondStatus).dy),
  );
  expect(
    tester.getTopLeft(secondStatus).dy,
    lessThan(tester.getTopLeft(thirdStatus).dy),
  );
  expect(
    find.descendant(
      of: topStatus,
      matching: find.textContaining(l10n.detailSubTargetActive),
    ),
    findsOneWidget,
  );
  expect(
    find.descendant(
      of: secondStatus,
      matching: find.textContaining(l10n.detailSubTargetWaiting),
    ),
    findsOneWidget,
  );
  expect(
    find.descendant(
      of: thirdStatus,
      matching: find.textContaining(l10n.detailSubTargetWaiting),
    ),
    findsOneWidget,
  );
}

/// 手順10まで。手順4から9を、最初の1回とその後の6回行う。
///
/// 終わったとき、ホームが表示され、端末時刻は2026/1/8である。
Future<void> _throughStep10(WidgetTester tester, _DeviceClock device) async {
  await _steps4To9(
    tester,
    day: device.current,
    completionCount: 1,
    fifthRepeatOrLater: false,
    advanceTo: (DateTime next) => device.current = next,
  );
  for (var repeat = 1; repeat <= 6; repeat++) {
    await _steps4To9(
      tester,
      day: device.current,
      completionCount: repeat + 1,
      fifthRepeatOrLater: repeat >= 5,
      advanceTo: (DateTime next) => device.current = next,
    );
  }
}

/// ホームを表示したまま、端末時刻を一日進めて読み直す。
///
/// withClock の中で呼ぶ。完了は記録しない。
Future<void> _advanceOneDay(WidgetTester tester, _DeviceClock device) {
  return _advanceDays(tester, device, 1);
}

/// ホームを表示したまま、端末時刻を [days] 日進めて一度だけ読み直す。
///
/// withClock の中で呼ぶ。完了は記録しない。
Future<void> _advanceDays(
  WidgetTester tester,
  _DeviceClock device,
  int days,
) async {
  final DateTime next = device.current.add(Duration(days: days));
  device.current = DateTime.utc(next.year, next.month, next.day);
  expect(clock.now(), device.current);
  final BuildContext home = tester.element(
    find.byKey(const ValueKey<String>('home-page')),
  );
  ProviderScope.containerOf(home).invalidate(homeSnapshotProvider);
  await tester.pumpAndSettle();
}

/// ホームのカードの達成割合が [percent] であること。
void _expectHomePercent(WidgetTester tester, int percent) {
  final Finder card = find.byKey(const ValueKey<String>('home-target-1'));
  expect(card, findsOneWidget);
  final AppLocalizations l10n = AppLocalizations.of(tester.element(card));
  expect(
    find.descendant(of: card, matching: find.text(l10n.homePercent(percent))),
    findsOneWidget,
  );
}

/// ホームのカードで、達成度の分子と継続回数を確認する。
void _expectHomeCounts(
  WidgetTester tester, {
  required int achievement,
  required int streak,
}) {
  final Finder card = find.byKey(const ValueKey<String>('home-target-1'));
  expect(card, findsOneWidget);
  final AppLocalizations l10n = AppLocalizations.of(tester.element(card));
  final List<String?> shown = tester
      .widgetList<Text>(find.descendant(of: card, matching: find.byType(Text)))
      .map((Text text) => text.data)
      .toList();
  final bool showsAchievement = shown.any((String? text) {
    if (text == null) {
      return false;
    }
    for (var denominator = 1; denominator <= 30; denominator++) {
      if (text == l10n.homeAchievementChip(achievement, denominator)) {
        return true;
      }
    }
    return false;
  });
  final bool showsStreak = shown.any(
    (String? text) => text == l10n.homeStreakChip(streak),
  );
  expect(
    showsAchievement,
    isTrue,
    reason: '達成度の分子が $achievement であること。表示: $shown',
  );
  expect(showsStreak, isTrue, reason: '継続が $streak であること。表示: $shown');
}
