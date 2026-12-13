import 'package:ayumion/features/main_target/domain/models/main_target.dart';
import 'package:ayumion/features/main_target/domain/models/section.dart';
import 'package:ayumion/features/main_target/domain/repository/main_target_repository.dart';
import 'package:ayumion/features/scheduled_session/application/action_board.dart';
import 'package:ayumion/features/scheduled_session/application/revise_action.dart';
import 'package:ayumion/features/scheduled_session/domain/repository/scheduled_session_repository.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';

/// 目指す姿と計画開始日を保存できなかった理由。
enum UpdateMainTargetPlanFailure {
  /// 目指す姿が空白だけ。
  emptyVision,

  /// 対象のメインターゲットが無い。
  missing,

  /// 段1が完了しているので、開始日は変えられない。
  stageClosed,

  /// 開始日（次回の予定日）が今日より前。
  pastDate,
}

/// 目指す姿と計画開始日の保存を拒否した。
final class UpdateMainTargetPlanException implements Exception {
  const UpdateMainTargetPlanException(this.failure);

  final UpdateMainTargetPlanFailure failure;

  @override
  String toString() => 'UpdateMainTargetPlanException(${failure.name})';
}

/// 保存したか、了承前の時刻の重なりがあるか。
final class UpdateMainTargetPlanResult {
  const UpdateMainTargetPlanResult({required this.saved, this.overlap});

  final bool saved;
  final ActionScheduleWarning? overlap;
}

/// 目指す姿と、段1のアクションの開始日だけを更新する。
///
/// 開始日はアクション編集と同じルールで変える。段1がまだ始まっていなければ開始日を、
/// 始まっていれば次回の予定日を動かし、完了していれば拒否する。
/// 段2以降の開始日、時刻、頻度、連続回数は変えない。
/// 別メインターゲットと時刻が重なるときは、了承するまで保存しない。
final class UpdateMainTargetPlan {
  const UpdateMainTargetPlan(this._targets, this._sessions);

  final MainTargetRepository _targets;
  final ScheduledSessionRepository _sessions;

  /// [planStartOn] が null なら、開始日は変えない。
  Future<UpdateMainTargetPlanResult> execute({
    required int mainTargetId,
    required String vision,
    required DateTime nowUtc,
    required Duration utcOffset,
    CalendarDate? planStartOn,
    bool acknowledgeOverlap = false,
  }) async {
    final String trimmed = vision.trim();
    if (trimmed.isEmpty) {
      throw const UpdateMainTargetPlanException(
        UpdateMainTargetPlanFailure.emptyVision,
      );
    }
    final MainTarget? target = await _targets.findById(mainTargetId);
    if (target == null) {
      throw const UpdateMainTargetPlanException(
        UpdateMainTargetPlanFailure.missing,
      );
    }
    if (planStartOn == null) {
      await _targets.save(target.copyWith(vision: trimmed));
      return const UpdateMainTargetPlanResult(saved: true);
    }
    final ReplaceDefinitionResult result;
    try {
      result = await ReviseAction(_targets, _sessions).execute(
        mainTargetId: target.id,
        actionId: _stageOne(target).action.id,
        startOn: planStartOn,
        nowUtc: nowUtc,
        utcOffset: utcOffset,
        acknowledgeOverlap: acknowledgeOverlap,
        finish: (MainTarget revised) => revised.copyWith(vision: trimmed),
      );
    } on ReviseActionException catch (error) {
      throw UpdateMainTargetPlanException(switch (error.failure) {
        ReviseActionFailure.missing => UpdateMainTargetPlanFailure.missing,
        ReviseActionFailure.sectionClosed =>
          UpdateMainTargetPlanFailure.stageClosed,
        ReviseActionFailure.invalidRevision =>
          UpdateMainTargetPlanFailure.pastDate,
      });
    }
    return UpdateMainTargetPlanResult(
      saved: result.saved,
      overlap: result.overlap,
    );
  }
}

Section _stageOne(MainTarget target) {
  for (final Section section in target.sections) {
    if (section.stage.value == 1) {
      return section;
    }
  }
  throw DomainInvariantException('段1のアクションがありません。');
}
