import 'package:ayumion/app/ayumion_app.dart';
import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/scheduled_session/presentation/running_timer_feedback.dart';
import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/drift_main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/repository/drift_scheduled_session_repository.dart';
import 'package:ayumion/features/user/infrastructure/repository/drift_user_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../domain/support/fixtures.dart';

/// Opens the app on an in-memory database and waits until boot finishes.
Future<AppDatabase> pumpAyumion(
  WidgetTester tester, {
  bool withTarget = false,
  List<MainTarget>? targets,
  ThemeMode themeMode = ThemeMode.system,
  Locale? locale,
  DateTime Function()? now,
  RunningTimerFeedback? timerFeedback,
}) async {
  final AppDatabase database = AppDatabase(NativeDatabase.memory());
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await database.close();
  });
  if (withTarget || targets != null) {
    await DriftUserRepository(database).ensureCurrent();
    final DriftMainTargetRepository repository = DriftMainTargetRepository(
      database,
      DriftScheduledSessionRepository(database),
    );
    final List<MainTarget> stored = targets ?? <MainTarget>[sampleMainTarget()];
    for (final MainTarget target in stored) {
      await repository.save(target);
    }
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        wallClockProvider.overrideWithValue(
          now ?? () => DateTime.utc(2026, 10, 16),
        ),
        runningTimerFeedbackProvider.overrideWithValue(
          timerFeedback ?? const SilentRunningTimerFeedback(),
        ),
      ],
      child: AyumionApp(themeMode: themeMode, locale: locale),
    ),
  );
  await pumpUntilReady(tester);
  return database;
}

/// Boot has no ticker, so wait until setup or home is on screen.
Future<void> pumpUntilReady(WidgetTester tester) async {
  await tester.pump();
  for (var attempt = 0; attempt < 40; attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
    final bool ready =
        find
            .byKey(const ValueKey<String>('setup-primary'))
            .evaluate()
            .isNotEmpty ||
        find.byKey(const ValueKey<String>('home-page')).evaluate().isNotEmpty ||
        find
            .byKey(const ValueKey<String>('action-page'))
            .evaluate()
            .isNotEmpty ||
        find.text('Could not open your goals.').evaluate().isNotEmpty;
    if (ready) {
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('The app did not leave the boot screen.');
}

/// テストでは端末のバイブレーションを呼ばない。
final class SilentRunningTimerFeedback implements RunningTimerFeedback {
  const SilentRunningTimerFeedback();

  @override
  Future<void> play() async {}

  @override
  Future<void> stop() async {}
}
