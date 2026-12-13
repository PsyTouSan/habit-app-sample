import 'dart:async';

import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/app/locale_resolution.dart';
import 'package:ayumion/app/router.dart';
import 'package:ayumion/app/theme/app_theme.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_command.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Root widget. Theme follows the device unless a test overrides it.
class AyumionApp extends HookConsumerWidget {
  const AyumionApp({super.key, this.themeMode = ThemeMode.system, this.locale});

  final ThemeMode themeMode;
  final Locale? locale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = useMemoized(createAppRouter);
    useEffect(() => router.dispose, [router]);
    useEffect(() {
      final ReminderScheduler scheduler = ref.read(reminderSchedulerProvider);
      scheduler.setOnCommand((ReminderCommand command) {
        ref.read(reminderSignalProvider.notifier).deliver(command);
      });
      return () => scheduler.setOnCommand(null);
    }, const <Object?>[]);
    useEffect(() {
      const MethodChannel channel = MethodChannel('ayumion/system_time');
      channel.setMethodCallHandler((MethodCall call) async {
        if (call.method != 'changed') {
          return;
        }
        final DateTime now = ref.read(wallClockProvider)();
        try {
          await ref
              .read(syncRemindersProvider)
              .execute(nowUtc: now.toUtc(), utcOffset: now.timeZoneOffset);
        } catch (_) {
          // 次の予約に失敗しても、今出ている通知は残す。
        }
      });
      return () => channel.setMethodCallHandler(null);
    }, const <Object?>[]);
    ref.listen<ReminderCommand?>(reminderSignalProvider, (previous, next) {
      if (next == null) {
        return;
      }
      unawaited(_followReminder(ref, router, next));
    });

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      localeListResolutionCallback: resolveAppLocale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

Future<void> _followReminder(
  WidgetRef ref,
  GoRouter router,
  ReminderCommand command,
) async {
  final DateTime now = ref.read(wallClockProvider)();
  try {
    if (command.kind == ReminderCommandKind.complete) {
      await ref
          .read(respondToReminderProvider)
          .complete(
            actionId: command.actionId,
            executedOn: command.executedOn,
            nowUtc: now.toUtc(),
            utcOffset: now.timeZoneOffset,
          );
      ref.invalidate(homeSnapshotProvider);
      router.go('/home');
    } else {
      final int? sessionId = await ref
          .read(respondToReminderProvider)
          .open(actionId: command.actionId, executedOn: command.executedOn);
      if (sessionId != null) {
        ref.read(sessionStartedAtProvider.notifier).remember(sessionId, now);
      }
      ref.invalidate(homeSnapshotProvider);
      router.go('/action');
    }
  } catch (_) {
    // 通知の操作に失敗しても、いま開いている画面は残す。
  }
  try {
    await ref
        .read(syncRemindersProvider)
        .execute(nowUtc: now.toUtc(), utcOffset: now.timeZoneOffset);
  } catch (_) {
    // 次の予約に失敗しても、いまの完了や着手は残す。
  }
}
