import 'package:ayumion/app/dependencies.dart';
import 'package:ayumion/features/scheduled_session/application/action_board.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Opens setup when the device has no main target, otherwise the home tab.
class BootPage extends HookConsumerWidget {
  const BootPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ValueNotifier<int> attempt = useState(0);
    final ValueNotifier<bool> failed = useState(false);

    useEffect(() {
      var active = true;
      Future<void> route() async {
        try {
          ref
              .read(reminderSchedulerProvider)
              .useLabels(
                start: l10n.reminderStartAction,
                complete: l10n.reminderCompleteAction,
                channelName: l10n.reminderChannelName,
                channelDescription: l10n.reminderChannelDescription,
              );
          final user = await ref.read(userRepositoryProvider).ensureCurrent();
          // デバッグの本起動だけ、朝の運動の見本が無ければ入れる。
          // ウィジェットテストは別の束縛なので、空のままセットアップへ進む。
          if (kDebugMode && WidgetsBinding.instance is WidgetsFlutterBinding) {
            await ref.read(ensureDebugMorningExerciseProvider).execute();
          }
          final targets = await ref
              .read(mainTargetRepositoryProvider)
              .findByUserId(user.id);
          final sessions = await ref
              .read(scheduledSessionRepositoryProvider)
              .findByUserId(user.id);
          final DateTime now = ref.read(wallClockProvider)();
          try {
            await ref
                .read(syncRemindersProvider)
                .execute(nowUtc: now.toUtc(), utcOffset: now.timeZoneOffset);
          } catch (_) {
            // 予約に失敗しても、ホームかセットアップへ進む。
          }
          final bool openAction = const ActionBoardBuilder()
              .build(
                targets: targets,
                sessions: sessions,
                now: now,
                utcOffset: now.timeZoneOffset,
              )
              .openOnLaunch;
          if (!active || !context.mounted) {
            return;
          }
          if (targets.isEmpty) {
            context.go('/setup');
          } else {
            context.go(openAction ? '/action' : '/home');
          }
        } catch (_) {
          if (!active || !context.mounted) {
            return;
          }
          failed.value = true;
        }
      }

      failed.value = false;
      route();
      return () {
        active = false;
      };
    }, <Object?>[attempt.value]);

    return Scaffold(
      body: Center(
        child: failed.value
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(l10n.setupLoadFailed),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => attempt.value += 1,
                    child: Text(l10n.setupRetry),
                  ),
                ],
              )
            : Text(l10n.setupLoading),
      ),
    );
  }
}
