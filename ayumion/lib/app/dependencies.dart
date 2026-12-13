import 'package:ayumion/app/database/app_database.dart';
import 'package:ayumion/features/main_target/application/complete_initial_setup.dart';
import 'package:ayumion/features/main_target/application/delete_main_target.dart';
import 'package:ayumion/features/main_target/application/morning_exercise_main_target.dart';
import 'package:ayumion/features/main_target/application/home_board.dart';
import 'package:ayumion/features/main_target/application/sync_reminders.dart';
import 'package:ayumion/features/main_target/application/update_main_target_composition.dart';
import 'package:ayumion/features/main_target/application/update_main_target_plan.dart';
import 'package:ayumion/features/main_target/domain/models/reminder_command.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/main_target/infrastructure/notifications/local_reminder_scheduler.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/drift_main_target_repository.dart';
import 'package:ayumion/features/main_target/infrastructure/repository/publishing_main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/application/apply_due_relief.dart';
import 'package:ayumion/features/scheduled_session/application/execute_session.dart';
import 'package:ayumion/features/scheduled_session/application/respond_to_reminder.dart';
import 'package:ayumion/features/scheduled_session/application/review_occurrence.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/features/scheduled_session/presentation/running_timer_feedback.dart';
import 'package:ayumion/features/scheduled_session/infrastructure/repository/drift_scheduled_session_repository.dart';
import 'package:ayumion/features/user/domain/repository/user_repository.dart';
import 'package:ayumion/features/user/infrastructure/repository/drift_user_repository.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// 端末のローカルデータベース。テストはメモリ上のインスタンスで上書きする。
final Provider<AppDatabase> appDatabaseProvider = Provider<AppDatabase>((
  Ref ref,
) {
  final AppDatabase database = AppDatabase();
  ref.onDispose(database.close);
  return database;
});

/// 画面が「今日」と通知の基準時刻を読む時計。
final Provider<DateTime Function()> wallClockProvider =
    Provider<DateTime Function()>((Ref ref) => DateTime.now);

final Provider<UserRepository> userRepositoryProvider =
    Provider<UserRepository>(
      (Ref ref) => DriftUserRepository(ref.watch(appDatabaseProvider)),
    );

final Provider<ScheduledSessionRepository> scheduledSessionRepositoryProvider =
    Provider<ScheduledSessionRepository>(
      (Ref ref) =>
          DriftScheduledSessionRepository(ref.watch(appDatabaseProvider)),
    );

final Provider<ReminderScheduler> reminderSchedulerProvider =
    Provider<ReminderScheduler>((Ref ref) => LocalReminderScheduler());

final Provider<SyncReminders> syncRemindersProvider = Provider<SyncReminders>(
  (Ref ref) => SyncReminders(
    ref.watch(userRepositoryProvider),
    ref.watch(mainTargetRepositoryProvider),
    ref.watch(scheduledSessionRepositoryProvider),
    ref.watch(reminderSchedulerProvider),
  ),
);

/// 通知から届いた操作。画面が聞いて、着手か完了へ進める。
final NotifierProvider<ReminderSignal, ReminderCommand?>
reminderSignalProvider = NotifierProvider<ReminderSignal, ReminderCommand?>(
  ReminderSignal.new,
);

final Provider<MainTargetRepository> mainTargetRepositoryProvider =
    Provider<MainTargetRepository>((Ref ref) {
      final DriftMainTargetRepository inner = DriftMainTargetRepository(
        ref.watch(appDatabaseProvider),
        ref.watch(scheduledSessionRepositoryProvider),
      );
      return PublishingMainTargetRepository(inner, () {
        final DateTime now = ref.read(wallClockProvider)();
        return ref
            .read(syncRemindersProvider)
            .execute(nowUtc: now.toUtc(), utcOffset: now.timeZoneOffset);
      });
    });

final Provider<RespondToReminder> respondToReminderProvider =
    Provider<RespondToReminder>(
      (Ref ref) => RespondToReminder(
        ref.watch(userRepositoryProvider),
        ref.watch(mainTargetRepositoryProvider),
        ref.watch(executeSessionProvider),
      ),
    );

final Provider<ExecuteSession> executeSessionProvider =
    Provider<ExecuteSession>(
      (Ref ref) => ExecuteSession(
        ref.watch(mainTargetRepositoryProvider),
        ref.watch(scheduledSessionRepositoryProvider),
      ),
    );

/// カレンダーと詳細から、過去の1回を記録または取り消す。
final Provider<ReviewOccurrence> reviewOccurrenceProvider =
    Provider<ReviewOccurrence>(
      (Ref ref) => ReviewOccurrence(
        ref.watch(mainTargetRepositoryProvider),
        ref.watch(scheduledSessionRepositoryProvider),
      ),
    );

/// 着手した瞬間。画面の経過時間だけに使い、保存しない。
final NotifierProvider<SessionStartedAt, Map<int, DateTime>>
sessionStartedAtProvider =
    NotifierProvider<SessionStartedAt, Map<int, DateTime>>(
      SessionStartedAt.new,
    );

final Provider<CompleteInitialSetup> completeInitialSetupProvider =
    Provider<CompleteInitialSetup>(
      (Ref ref) => CompleteInitialSetup(
        ref.watch(userRepositoryProvider),
        ref.watch(mainTargetRepositoryProvider),
      ),
    );

/// デバッグ起動だけが呼ぶ。朝の運動の見本が無ければ保存する。
final Provider<EnsureDebugMorningExercise> ensureDebugMorningExerciseProvider =
    Provider<EnsureDebugMorningExercise>(
      (Ref ref) => EnsureDebugMorningExercise(
        ref.watch(userRepositoryProvider),
        ref.watch(mainTargetRepositoryProvider),
      ),
    );

final Provider<UpdateMainTargetComposition>
updateMainTargetCompositionProvider = Provider<UpdateMainTargetComposition>(
  (Ref ref) => UpdateMainTargetComposition(
    ref.watch(mainTargetRepositoryProvider),
    ref.watch(scheduledSessionRepositoryProvider),
  ),
);

final Provider<UpdateMainTargetPlan> updateMainTargetPlanProvider =
    Provider<UpdateMainTargetPlan>(
      (Ref ref) => UpdateMainTargetPlan(
        ref.watch(mainTargetRepositoryProvider),
        ref.watch(scheduledSessionRepositoryProvider),
      ),
    );

final Provider<DeleteMainTarget> deleteMainTargetProvider =
    Provider<DeleteMainTarget>(
      (Ref ref) => DeleteMainTarget(ref.watch(mainTargetRepositoryProvider)),
    );

/// ホームと詳細が共有する、いまのメインターゲットと予定。
final Provider<ApplyDueRelief> applyDueReliefProvider =
    Provider<ApplyDueRelief>(
      (Ref ref) => ApplyDueRelief(
        ref.watch(mainTargetRepositoryProvider),
        ref.watch(scheduledSessionRepositoryProvider),
      ),
    );

final FutureProvider<HomeSnapshot> homeSnapshotProvider =
    FutureProvider<HomeSnapshot>((Ref ref) async {
      final DateTime now = ref.watch(wallClockProvider)();
      final user = await ref.watch(userRepositoryProvider).ensureCurrent();
      final DueReliefResult applied = await ref
          .watch(applyDueReliefProvider)
          .apply(
            userId: user.id,
            nowUtc: now.toUtc(),
            utcOffset: now.timeZoneOffset,
          );
      return const HomeBoardBuilder().assemble(
        targets: applied.targets,
        sessions: applied.sessions,
        now: now,
        utcOffset: now.timeZoneOffset,
        prompts: applied.prompts,
      );
    });

/// 実行中画面で、予定の長さに達したときに1回鳴らす合図。
final Provider<RunningTimerFeedback> runningTimerFeedbackProvider =
    Provider<RunningTimerFeedback>(
      (Ref ref) => const SystemRunningTimerFeedback(),
    );

/// ホームの「開く」が指定したメインターゲット。アクションタブでは消す。
final NotifierProvider<ActionFocusRequest, int?> actionFocusRequestProvider =
    NotifierProvider<ActionFocusRequest, int?>(ActionFocusRequest.new);

/// 案内カードから開くあいだだけ、そのメインターゲットを前面にする。
final class ActionFocusRequest extends Notifier<int?> {
  @override
  int? build() => null;

  void show(int mainTargetId) => state = mainTargetId;

  void clear() => state = null;
}

/// 通知のタップを1件ずつ画面へ渡す。
final class ReminderSignal extends Notifier<ReminderCommand?> {
  @override
  ReminderCommand? build() => null;

  void deliver(ReminderCommand command) => state = command;
}

/// 着手時刻をセッションIDごとに覚える。
final class SessionStartedAt extends Notifier<Map<int, DateTime>> {
  @override
  Map<int, DateTime> build() => <int, DateTime>{};

  void remember(int sessionId, DateTime at) {
    state = <int, DateTime>{...state, sessionId: at};
  }
}
