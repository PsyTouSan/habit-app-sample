import 'package:ayumion/features/main_target/domain/models/goal_consecutive_count.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';

/// 初回セットアップの入力。達成割合は含めない。
enum SetupConditionKind {
  /// 開始と完了を時刻で表す。
  time,

  /// 開始と完了を文章で表す。
  text,
}

/// サブターゲット1件分。目指す姿は空でもよい。
final class SetupSubTargetDraft {
  const SetupSubTargetDraft({
    this.id,
    this.vision,
    this.goalConsecutiveCount = defaultGoalConsecutiveCount,
  });

  /// 保存済みのサブターゲット。新規なら null。
  final int? id;
  final String? vision;
  final int goalConsecutiveCount;
}

/// 区間1つ分のアクション。最後の区間の [goalConsecutiveCount] だけを区間に使う。
final class SetupActionDraft {
  const SetupActionDraft({
    this.actionId,
    this.sectionId,
    required this.content,
    required this.startOn,
    required this.kind,
    this.startTime,
    this.endTime,
    this.startText,
    this.endText,
    this.place,
    required this.intervalDays,
    required this.notificationEnabled,
    this.remindLeadMinutes,
    this.notificationTime,
    this.goalConsecutiveCount = defaultGoalConsecutiveCount,
  });

  final String content;
  final CalendarDate startOn;
  final SetupConditionKind kind;
  final ClockTime? startTime;
  final ClockTime? endTime;
  final String? startText;
  final String? endText;
  final String? place;
  final int intervalDays;
  final bool notificationEnabled;
  final int? remindLeadMinutes;
  final ClockTime? notificationTime;
  final int goalConsecutiveCount;

  /// 保存済みのアクション。新規なら null。
  final int? actionId;

  /// 保存済みの区間。新規なら null。
  final int? sectionId;
}

/// メインターゲット1件と、そのサブターゲット、区間ごとのアクション。
final class SetupMainTargetDraft {
  const SetupMainTargetDraft({
    this.id,
    required this.vision,
    required this.subTargets,
    required this.actions,
  });

  /// 保存済みのメインターゲット。新規なら null。
  final int? id;

  final String vision;
  final List<SetupSubTargetDraft> subTargets;
  final List<SetupActionDraft> actions;
}
