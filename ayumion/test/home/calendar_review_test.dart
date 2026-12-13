import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/morning_exercise_main_target.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/presentation/widgets/calendar/occurrence_review_sheet.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/detail_calendar_panel.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/main_target_detail_page.dart';
import 'package:ayumion/features/main_target/presentation/widgets/relief/relief_prompt_sheet.dart';
import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../support/pump_app.dart';

/// detail_calendar_panel.dart の表示を確認する。
///
/// 手順1から21。2026/1/1 に朝の運動を開き、日付ごとの一覧と凡例、完了記録を見る。
/// 手順16は、初日の手順4から15のあと、同じ操作をさらに6回繰り返す。
/// 5回目以降の今日は「毎朝10分歩く」だけである。6回目の1/6は記録済みで完了である。
/// 手順17から21は、1/8から3日休んだ1/11に、救済後の予定と1/10の記録を見る。
///
/// テストごとにアプリの状態は消えるので、各テストは手前の手順をやり直してから、
/// その手順を確かめる。
void main() {
  group('振り返りカレンダー', () {
    test('1. 端末時刻を2026/1/1にする', () {
      final _DeviceClock device = _DeviceClock();
      withClock(device.clock, () {
        expect(clock.now(), DateTime.utc(2026, 1, 1));
      });
    });

    testWidgets('2. アプリを起動し、メインターゲットを作成する', (tester) async {
      await _runScenario(tester, lastStep: 2);
    });

    testWidgets('3. ホームにファクトリのカードが表示される', (tester) async {
      await _runScenario(tester, lastStep: 3);
    });

    for (final MapEntry<int, String> step in _cycleStepTitles.entries) {
      testWidgets('${step.key}. ${step.value}', (tester) async {
        await _runScenario(tester, lastStep: step.key);
      });
    }

    group('16. 手順4から15を6回繰り返す', () {
      for (var repeat = 1; repeat <= 6; repeat++) {
        final DateTime day = DateTime(2026, 1, 1 + repeat);
        testWidgets('$repeat回目 (${day.month}/${day.day})', (tester) async {
          await _runScenario(tester, lastStep: 16, repeats: repeat);
        });
      }
    });

    for (final MapEntry<int, String> step in _afterLapseStepTitles.entries) {
      testWidgets('${step.key}. ${step.value}', (tester) async {
        await _runScenario(tester, lastStep: step.key, repeats: 6);
      });
    }
  });
}

const Map<int, String> _afterLapseStepTitles = <int, String>{
  17: '端末時刻を3日進めると1/11になり、救済シートが出たら閉じる',
  18: '1/11と1/13の一覧には毎朝10分歩くだけがある',
  19: '1/16の一覧には毎朝20分歩くだけがある',
  20: '1/10を記録シートから完了にする',
  21: '1/13の一覧には毎朝20分歩くだけがある',
};

const Map<int, String> _cycleStepTitles = <int, String>{
  4: 'カードから詳細を開く',
  5: '達成カレンダーが表示される',
  6: '1/6の一覧には毎朝10分歩くだけがある',
  7: '1/6の凡例は未完了である',
  8: '1/11の一覧には毎朝20分歩くだけがある',
  9: '1/11の凡例は未完了である',
  10: '今日の一覧には毎朝5分歩くだけがある',
  11: '今日の凡例は未完了である',
  12: '記録シートから完了にする',
  13: '今日が完了になっている',
  14: 'ホームへ戻る',
  15: '端末時刻を一日進める',
};

final class _DeviceClock {
  DateTime current = DateTime.utc(2026, 1, 1);
  late final Clock clock = Clock(() => current);
}

/// 手順1から [lastStep] までを続けて行う。
///
/// [lastStep] が16のときは、初日の手順4から15のあと、[repeats] 回だけ繰り返す。
Future<void> _runScenario(
  WidgetTester tester, {
  required int lastStep,
  int repeats = 0,
}) async {
  // 1. 端末時刻を2026/1/1にする。
  final _DeviceClock device = _DeviceClock();
  await withClock(device.clock, () async {
    expect(clock.now(), DateTime.utc(2026, 1, 1));

    // 2. アプリを起動し、メインターゲットを作成する。
    await _launch(tester, device);
    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('setup-primary')), findsNothing);
    if (lastStep < 3) {
      return;
    }

    // 3. ホームにファクトリの内容に合うカードが表示される。
    _expectHomeCard();
    if (lastStep < 4) {
      return;
    }

    // 4から15. 初日の操作。
    await _steps4To15(
      tester,
      device,
      lastStep: lastStep < 16 ? lastStep : 15,
      secondStage: false,
      sixthDayCompleted: false,
    );
    if (lastStep < 16) {
      return;
    }
    expect(device.current, DateTime.utc(2026, 1, 2));

    // 16. 手順4から15を繰り返す。
    for (var repeat = 1; repeat <= repeats; repeat++) {
      await _steps4To15(
        tester,
        device,
        lastStep: 15,
        secondStage: repeat >= 5,
        sixthDayCompleted: repeat == 6,
      );
      expect(device.current, DateTime.utc(2026, 1, 2 + repeat));
    }
    if (lastStep < 17) {
      return;
    }

    // 17から21. 3日休んだあとの予定と記録。
    await _steps17To21(tester, device, lastStep: lastStep);
  });
}

/// 手順17から [lastStep] まで。手順16を6回終えた1/8から始める。
Future<void> _steps17To21(
  WidgetTester tester,
  _DeviceClock device, {
  required int lastStep,
}) async {
  // 17. 端末時刻を3日進めると1/11になる。救済の提案シートが出たら、外側を押して閉じる。
  device.current = device.current.add(const Duration(days: 3));
  expect(clock.now(), DateTime.utc(2026, 1, 11));
  final BuildContext home = tester.element(
    find.byKey(const ValueKey<String>('home-page')),
  );
  ProviderScope.containerOf(home).invalidate(homeSnapshotProvider);
  await tester.pumpAndSettle();
  if (find.byType(ReliefPromptSheet).evaluate().isNotEmpty) {
    await tester.tapAt(const Offset(400, 20));
    await tester.pumpAndSettle();
    expect(find.byType(ReliefPromptSheet), findsNothing);
  }
  expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
  if (lastStep < 18) {
    return;
  }

  // 18. カードを開き、1/11と1/13の一覧には毎朝10分歩くだけがある。
  await tester.tap(find.byKey(const ValueKey<String>('home-target-1')));
  await tester.pumpAndSettle();
  for (final int day in <int>[11, 13]) {
    await _selectDay(tester, day);
    expect(_fullDate(tester, DateTime(2026, 1, day)), findsOneWidget);
    _expectOnlyAction('毎朝10分歩く');
  }
  if (lastStep < 19) {
    return;
  }

  // 19. 1/16の一覧には毎朝20分歩くだけがある。
  await _selectDay(tester, 16);
  expect(_fullDate(tester, DateTime(2026, 1, 16)), findsOneWidget);
  _expectOnlyAction('毎朝20分歩く');
  if (lastStep < 20) {
    return;
  }

  // 20. 1/10の要素から記録シートを開き、完了にする。
  await _selectDay(tester, 10);
  expect(_fullDate(tester, DateTime(2026, 1, 10)), findsOneWidget);
  final Finder row = find.descendant(
    of: _dayActionList(),
    matching: find.byType(Card),
  );
  expect(row, findsOneWidget);
  await tester.tap(row);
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
  if (lastStep < 21) {
    return;
  }

  // 21. 1/13の一覧には毎朝20分歩くだけがある。
  await _selectDay(tester, 13);
  expect(_fullDate(tester, DateTime(2026, 1, 13)), findsOneWidget);
  _expectOnlyAction('毎朝20分歩く');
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

void _expectHomeCard() {
  final Finder card = find.byKey(const ValueKey<String>('home-target-1'));
  expect(card, findsOneWidget);
  for (final String text in <String>[
    morningExerciseVision,
    'Step 1 / 3',
    'Progress: 0 / 20',
    'Next: Today 06:00 "毎朝5分歩く"',
  ]) {
    expect(
      find.descendant(of: card, matching: find.text(text)),
      findsOneWidget,
    );
  }
}

/// 手順4から [lastStep] まで。
///
/// [secondStage] のとき、手順10の今日の一覧は「毎朝10分歩く」だけである。
/// [sixthDayCompleted] のとき、手順7の1/6は前日に記録済みなので完了である。
/// 手順15まで行うと、ホームが表示され、端末時刻は一日進んでいる。
Future<void> _steps4To15(
  WidgetTester tester,
  _DeviceClock device, {
  required int lastStep,
  required bool secondStage,
  required bool sixthDayCompleted,
}) async {
  final DateTime day = device.current;

  // 4. カードを開くと、メインターゲット詳細が表示される。
  await tester.tap(find.byKey(const ValueKey<String>('home-target-1')));
  await tester.pumpAndSettle();
  expect(find.byType(MainTargetDetailPage), findsOneWidget);
  expect(find.text(morningExerciseVision), findsWidgets);
  expect(find.text('Progress'), findsOneWidget);
  expect(find.text('Current status'), findsOneWidget);
  if (lastStep < 5) {
    return;
  }

  // 5. 達成カレンダーが表示される。
  expect(find.byType(DetailCalendarPanel), findsOneWidget);
  expect(find.text('January 2026'), findsOneWidget);
  if (lastStep < 6) {
    return;
  }

  // 6. 1/6の一覧には、毎朝10分歩くだけがある。
  await _selectDay(tester, 6);
  expect(_fullDate(tester, DateTime(2026, 1, 6)), findsOneWidget);
  _expectOnlyAction('毎朝10分歩く');
  if (lastStep < 7) {
    return;
  }

  // 7. 1/6の凡例。6回目は、前日に記録済みなので完了である。
  _expectLegend(sixthDayCompleted ? 'All completed' : 'Not completed');
  if (lastStep < 8) {
    return;
  }

  // 8. 1/11の一覧には、毎朝20分歩くだけがある。
  await _selectDay(tester, 11);
  expect(_fullDate(tester, DateTime(2026, 1, 11)), findsOneWidget);
  _expectOnlyAction('毎朝20分歩く');
  if (lastStep < 9) {
    return;
  }

  // 9. 1/11の凡例は未完了である。
  _expectLegend('Not completed');
  if (lastStep < 10) {
    return;
  }

  // 10. 今日の一覧。5回目以降は毎朝10分歩くだけである。
  final String todayAction = secondStage ? '毎朝10分歩く' : '毎朝5分歩く';
  await _selectDay(tester, day.day);
  expect(_fullDate(tester, day), findsOneWidget);
  _expectOnlyAction(todayAction);
  if (lastStep < 11) {
    return;
  }

  // 11. 今日の凡例は、記録する前なので未完了である。
  _expectLegend('Not completed');
  if (lastStep < 12) {
    return;
  }

  // 12. 今日の要素から記録シートを開き、完了にする。
  await tester.tap(
    find.descendant(of: _dayActionList(), matching: find.text(todayAction)),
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
  if (lastStep < 13) {
    return;
  }

  // 13. 達成カレンダーに戻り、その日が完了になっている。
  await tester.tap(find.text('Progress'));
  await tester.pumpAndSettle();
  await _selectDay(tester, day.day);
  expect(_fullDate(tester, day), findsOneWidget);
  expect(find.byType(DetailCalendarPanel), findsOneWidget);
  _expectLegend('All completed');
  final Finder tile = find.ancestor(
    of: find.descendant(of: _dayActionList(), matching: find.text(todayAction)),
    matching: find.byType(Card),
  );
  expect(tile, findsOneWidget);
  expect(
    find.descendant(of: tile, matching: find.text('Completed')),
    findsWidgets,
  );
  if (lastStep < 14) {
    return;
  }

  // 14. ひとつ前の画面に戻り、ホームが表示される。
  await tester.tap(find.byType(BackButtonIcon));
  await tester.pumpAndSettle();
  expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);
  expect(find.byType(MainTargetDetailPage), findsNothing);
  if (lastStep < 15) {
    return;
  }

  // 15. 端末時刻を一日進める。
  final DateTime next = day.add(const Duration(days: 1));
  device.current = DateTime.utc(next.year, next.month, next.day);
  expect(clock.now(), device.current);
  final BuildContext home = tester.element(
    find.byKey(const ValueKey<String>('home-page')),
  );
  ProviderScope.containerOf(home).invalidate(homeSnapshotProvider);
  await tester.pumpAndSettle();
}

Future<void> _selectDay(WidgetTester tester, int day) async {
  await tester.tap(find.byKey(ValueKey<String>('detail-day-$day')));
  await tester.pumpAndSettle();
}

Finder _fullDate(WidgetTester tester, DateTime day) {
  final String fullDate = MaterialLocalizations.of(
    tester.element(find.byType(MainTargetDetailPage)),
  ).formatFullDate(DateTime(day.year, day.month, day.day));
  return find.text(fullDate);
}

/// 選択日の _DayActionList。非公開のため、カレンダー内の ListView で探す。
Finder _dayActionList() {
  return find.descendant(
    of: find.byType(DetailCalendarPanel),
    matching: find.byType(ListView),
  );
}

/// 一覧に [name] の要素が一つだけあること。
void _expectOnlyAction(String name) {
  final Finder list = _dayActionList();
  expect(list, findsOneWidget);
  expect(find.descendant(of: list, matching: find.text(name)), findsOneWidget);
  for (final String other in <String>['毎朝5分歩く', '毎朝10分歩く', '毎朝20分歩く']) {
    if (other == name) {
      continue;
    }
    expect(find.descendant(of: list, matching: find.text(other)), findsNothing);
  }
  expect(
    find.descendant(of: list, matching: find.byType(Card)),
    findsOneWidget,
  );
}

/// 選択日の凡例が [label] であること。_legendFor の表示を見る。
void _expectLegend(String label) {
  final Finder legend = find.byKey(
    const ValueKey<String>('calendar-selected-legend'),
  );
  expect(legend, findsOneWidget);
  expect(
    find.descendant(of: legend, matching: find.text(label)),
    findsOneWidget,
  );
}
