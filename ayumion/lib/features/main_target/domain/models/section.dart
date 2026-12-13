import 'package:ayumion/features/main_target/domain/models/action.dart';
import 'package:ayumion/features/main_target/domain/models/goal_consecutive_count.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'section.freezed.dart';

/// 隣り合う目標のあいだ。1区間につきアクションは1種類。
@freezed
class Section with _$Section {
  Section({
    required int id,
    required this.stage,
    required int? destinationSubTargetId,
    required int? goalConsecutiveCount,
    required this.action,
    required this.consecutiveCount,
    required this.accumulatedMissCount,
    required this.allowedMissCount,
    required int lowestStageReliefCount,
    required this.status,
    bool destinationAchieved = false,
    this.overdueFoldedThrough,
  }) : id = requirePositiveId(id, '区間ID'),
       destinationSubTargetId = _destination(
         destinationSubTargetId,
         goalConsecutiveCount,
       ),
       goalConsecutiveCount = _goal(
         destinationSubTargetId,
         goalConsecutiveCount,
       ),
       lowestStageReliefCount = _reliefCount(lowestStageReliefCount),
       destinationAchieved =
           destinationAchieved || status == TargetStatus.completed {
    if (accumulatedMissCount.value > allowedMissCount.value) {
      throw DomainInvariantException('未完了連続回数は、未完了許容回数を超えません。');
    }
  }

  /// サブターゲットへ向かう区間。目標連続回数はサブターゲット側が持つ。
  static Section towardSubTarget({
    required int id,
    required Stage stage,
    required int destinationSubTargetId,
    required Action action,
    ConsecutiveCount? consecutiveCount,
    AccumulatedMissCount? accumulatedMissCount,
    AllowedMissCount? allowedMissCount,
    int lowestStageReliefCount = 0,
    bool destinationAchieved = false,
    CalendarDate? overdueFoldedThrough,
    required TargetStatus status,
  }) {
    return Section(
      id: id,
      stage: stage,
      destinationSubTargetId: destinationSubTargetId,
      goalConsecutiveCount: null,
      action: action,
      consecutiveCount: consecutiveCount ?? ConsecutiveCount(),
      accumulatedMissCount: accumulatedMissCount ?? AccumulatedMissCount(),
      allowedMissCount: allowedMissCount ?? AllowedMissCount(),
      lowestStageReliefCount: lowestStageReliefCount,
      destinationAchieved: destinationAchieved,
      overdueFoldedThrough: overdueFoldedThrough,
      status: status,
    );
  }

  /// メインターゲットへ向かう最終区間。目標連続回数の初期値は7。
  static Section towardMainTarget({
    required int id,
    required Stage stage,
    int goalConsecutiveCount = defaultGoalConsecutiveCount,
    required Action action,
    ConsecutiveCount? consecutiveCount,
    AccumulatedMissCount? accumulatedMissCount,
    AllowedMissCount? allowedMissCount,
    int lowestStageReliefCount = 0,
    bool destinationAchieved = false,
    CalendarDate? overdueFoldedThrough,
    required TargetStatus status,
  }) {
    return Section(
      id: id,
      stage: stage,
      destinationSubTargetId: null,
      goalConsecutiveCount: goalConsecutiveCount,
      action: action,
      consecutiveCount: consecutiveCount ?? ConsecutiveCount(),
      accumulatedMissCount: accumulatedMissCount ?? AccumulatedMissCount(),
      allowedMissCount: allowedMissCount ?? AllowedMissCount(),
      lowestStageReliefCount: lowestStageReliefCount,
      destinationAchieved: destinationAchieved,
      overdueFoldedThrough: overdueFoldedThrough,
      status: status,
    );
  }

  @override
  final int id;

  @override
  final Stage stage;

  @override
  final int? destinationSubTargetId;

  @override
  final int? goalConsecutiveCount;

  @override
  final Action action;

  @override
  final ConsecutiveCount consecutiveCount;

  @override
  final AccumulatedMissCount accumulatedMissCount;

  @override
  final AllowedMissCount allowedMissCount;

  /// その区間で救済策が発動した回数。
  @override
  final int lowestStageReliefCount;

  @override
  final TargetStatus status;

  /// 到達先を達成済みか。
  ///
  /// 段を下げてこの区間を再び進行中にしても true のまま残し、達成割合の分子に数える。
  @override
  final bool destinationAchieved;

  /// 締め切り超過を折り込んだ最後の予定日。未設定なら、まだ折り込んでいない。
  @override
  final CalendarDate? overdueFoldedThrough;

  bool get isFinal => destinationSubTargetId == null;

  static int? _destination(
    int? destinationSubTargetId,
    int? goalConsecutiveCount,
  ) {
    _assertRoute(destinationSubTargetId, goalConsecutiveCount);
    if (destinationSubTargetId == null) {
      return null;
    }
    return requirePositiveId(destinationSubTargetId, '到達先サブターゲットID');
  }

  static int? _goal(int? destinationSubTargetId, int? goalConsecutiveCount) {
    _assertRoute(destinationSubTargetId, goalConsecutiveCount);
    if (destinationSubTargetId != null) {
      return null;
    }
    return requireAtLeast(goalConsecutiveCount!, 1, '目標連続回数');
  }

  static void _assertRoute(
    int? destinationSubTargetId,
    int? goalConsecutiveCount,
  ) {
    if (destinationSubTargetId == null && goalConsecutiveCount == null) {
      throw DomainInvariantException('最終区間には目標連続回数が必要です。');
    }
    if (destinationSubTargetId != null && goalConsecutiveCount != null) {
      throw DomainInvariantException('サブターゲットへ向かう区間は、目標連続回数を持ちません。');
    }
  }

  static int _reliefCount(int lowestStageReliefCount) {
    if (lowestStageReliefCount < 0) {
      throw DomainInvariantException('その区間での救済回数は0以上です。');
    }
    return lowestStageReliefCount;
  }
}
