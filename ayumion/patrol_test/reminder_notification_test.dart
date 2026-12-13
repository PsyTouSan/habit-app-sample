import 'package:ayumion/app/ayumion_app.dart';
import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/application/morning_exercise_main_target.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/drift_main_target_repository.dart';
import 'package:ayumion/features/main_target/presentation/widgets/detail/detail_calendar_panel.dart';
import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/repository/drift_scheduled_session_repository.dart';
import 'package:ayumion/features/user/infrastructure/repository/drift_user_repository.dart';
import 'package:ayumion/shared/domain/action_completion_path.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:clock/clock.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:patrol/patrol.dart';

import '../test/support/pump_app.dart';
import 'support/emulator_clock.dart';

/// 通知シェードの表示とタップ。`patrol test` で Android エミュレータ上で実行する。
///
/// 段1は 6:00 開始、30分前なので、ローカル 05:30 に「毎朝5分歩く」が出る。
void main() {
  // 通知が発火され、通知のクリックでアプリが開くことを確認する。手順1から8。
  patrolTest('通知をタップすると実行中のアクションが開く', ($) async {
    await _runOpen($);
  }, timeout: const Timeout(Duration(minutes: 5)));

  // 通知からアクションを完了できることを確認する。手順1から6。
  patrolTest('通知の完了で1月1日の毎朝5分歩くが完了になる', ($) async {
    await _runComplete($);
  }, timeout: const Timeout(Duration(minutes: 5)));
}

const String _walk = '毎朝5分歩く';

/// 英語ロケールの完了アクション。アプリの actionComplete と同じ文言。
const String _completeLabel = 'Complete';

Future<void> _runOpen(PatrolIntegrationTester $) async {
  final _DeviceClock device = _DeviceClock(DateTime(2026, 1, 1));
  await withClock(device.clock, () async {
    // 手順1。時刻を 2026/1/1 00:00 にする。
    expect(clock.now(), DateTime(2026, 1, 1));
    await setEmulatorLocalTime(device.current);
    await tryGrantNotificationPermission();
    // 手順2。アプリを起動し、ファクトリでメインターゲットを作る。
    await _launch($, device);
    expect(find.byKey(const ValueKey<String>('home-page')), findsOneWidget);

    // 手順3。時刻を 2026/1/1 05:00 にする。
    device.current = DateTime(2026, 1, 1, 5);
    expect(clock.now(), DateTime(2026, 1, 1, 5));
    await setEmulatorLocalTime(device.current);
    await $.platform.mobile.pressHome();
    await $.platform.mobile.openNotifications();
    // 手順4。通知はされない。
    expect(await _walkVisible($), isFalse);
    await $.platform.mobile.closeNotifications();

    // 手順5と7。時刻を 2026/1/1 06:30 にする。
    device.current = DateTime(2026, 1, 1, 6, 30);
    expect(clock.now(), DateTime(2026, 1, 1, 6, 30));
    await setEmulatorLocalTime(device.current);
    await $.platform.mobile.openNotifications();
    // 手順6と7。通知がされている。
    expect(await _walkVisible($), isTrue);
    // 手順8。通知をタップすると実行中の画面が出る。
    await $.platform.mobile.tapOnNotificationBySelector(
      Selector(textContains: _walk),
      timeout: const Duration(seconds: 20),
    );
    await $(
      find.byKey(const ValueKey<String>('action-running')),
    ).waitUntilVisible(timeout: const Duration(seconds: 20));
  });
}

Future<void> _runComplete(PatrolIntegrationTester $) async {
  final _DeviceClock device = _DeviceClock(DateTime(2026, 1, 1));
  await withClock(device.clock, () async {
    // 手順1。時刻を 2026/1/1 00:00 にする。
    expect(clock.now(), DateTime(2026, 1, 1));
    await setEmulatorLocalTime(device.current);
    await tryGrantNotificationPermission();
    // 手順2。アプリを起動し、ファクトリでメインターゲットを作る。
    final AppDatabase database = await _launch($, device);

    // 手順3。時刻を 2026/1/1 06:30 にし、通知がされている。
    device.current = DateTime(2026, 1, 1, 6, 30);
    expect(clock.now(), DateTime(2026, 1, 1, 6, 30));
    await setEmulatorLocalTime(device.current);
    await $.platform.mobile.pressHome();
    await $.platform.mobile.openNotifications();
    expect(await _walkVisible($), isTrue);
    // 手順4。通知内の完了を押す。
    await _tapComplete($);
    // 手順5。アプリを開くとホームなので、カードを押す。
    await $.platform.mobile.openApp();
    await $(
      find.byKey(const ValueKey<String>('home-page')),
    ).waitUntilVisible(timeout: const Duration(seconds: 20));
    await $(find.byKey(const ValueKey<String>('home-target-1'))).tap();

    // 手順6。1/1 の一覧に「毎朝5分歩く」があり、完了になっている。
    final PatrolFinder day = await $(
      find.byKey(const ValueKey<String>('detail-day-1')),
    ).scrollTo();
    await day.tap();
    final Finder list = find.descendant(
      of: find.byType(DetailCalendarPanel),
      matching: find.byType(ListView),
    );
    expect(list, findsOneWidget);
    final Finder title = find.descendant(of: list, matching: find.text(_walk));
    expect(title, findsOneWidget);
    final Finder card = find.ancestor(of: title, matching: find.byType(Card));
    expect(
      find.descendant(of: card, matching: find.text('Completed')),
      findsWidgets,
    );

    final List<ScheduledSession> stored = await DriftScheduledSessionRepository(
      database,
    ).findByUserId(1);
    final ScheduledSession recorded = stored.firstWhere((
      ScheduledSession session,
    ) {
      return session.definition.content == _walk &&
          session.executedOn == CalendarDate(year: 2026, month: 1, day: 1);
    });
    expect(recorded.completionPath, ActionCompletionPath.notification);
  });
}

Future<AppDatabase> _launch(
  PatrolIntegrationTester $,
  _DeviceClock device,
) async {
  final AppDatabase database = AppDatabase(NativeDatabase.memory());
  addTearDown(() async {
    await $.tester.pumpWidget(const SizedBox());
    await database.close();
  });
  await DriftUserRepository(database).ensureCurrent();
  await DriftMainTargetRepository(
    database,
    DriftScheduledSessionRepository(database),
  ).save(morningExerciseMainTarget());
  await $.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        wallClockProvider.overrideWithValue(device.clock.now),
        runningTimerFeedbackProvider.overrideWithValue(
          const SilentRunningTimerFeedback(),
        ),
      ],
      child: const AyumionApp(locale: Locale('en')),
    ),
  );
  await $(
    find.byKey(const ValueKey<String>('home-page')),
  ).waitUntilVisible(timeout: const Duration(seconds: 20));
  if (await $.platform.mobile.isPermissionDialogVisible()) {
    await $.platform.mobile.grantPermissionWhenInUse();
  }
  return database;
}

Future<bool> _walkVisible(PatrolIntegrationTester $) async {
  final visible = await $.platform.mobile.getNotifications();
  for (final notification in visible) {
    if (notification.title == _walk) {
      return true;
    }
  }
  return false;
}

Future<void> _tapComplete(PatrolIntegrationTester $) async {
  try {
    await $.platform.tap(
      Selector(text: _completeLabel),
      timeout: const Duration(seconds: 3),
    );
  } on Object {
    await $.platform.tap(
      Selector(resourceId: 'android:id/expand_button'),
      timeout: const Duration(seconds: 5),
    );
    await $.platform.tap(
      Selector(text: _completeLabel),
      timeout: const Duration(seconds: 10),
    );
  }
}

final class _DeviceClock {
  _DeviceClock(this.current);

  DateTime current;
  late final Clock clock = Clock(() => current);
}
