import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'relief_result.freezed.dart';

/// 救済の結果。保存せず、区間とサブターゲットの更新内容を表す。
enum ReliefKind {
  /// 目標連続回数を1つ下げる。
  lowerGoal,

  /// 段を1つ下げる。
  lowerStage,

  /// 同じ一手を出し続ける。
  continueSameAction,
}

@freezed
class ReliefResult with _$ReliefResult {
  ReliefResult({
    required this.kind,
    this.nextGoalConsecutiveCount,
    this.nextStage,
    this.suggestLowerHurdle = false,
  }) {
    switch (kind) {
      case ReliefKind.lowerGoal:
        if (nextGoalConsecutiveCount == null || nextGoalConsecutiveCount! < 1) {
          throw DomainInvariantException('下げるあとの目標連続回数は1以上です。');
        }
        if (nextStage != null) {
          throw DomainInvariantException('目標連続回数を下げる救済に、段は含めません。');
        }
      case ReliefKind.lowerStage:
        if (nextStage == null) {
          throw DomainInvariantException('段を下げる救済は、次の段を持ちます。');
        }
        if (nextGoalConsecutiveCount != null) {
          throw DomainInvariantException('段を下げる救済に、目標連続回数は含めません。');
        }
      case ReliefKind.continueSameAction:
        if (nextGoalConsecutiveCount != null || nextStage != null) {
          throw DomainInvariantException('同じ一手を続ける救済は、提案の有無だけを持ちます。');
        }
    }
  }

  static ReliefResult lowerGoal({
    required int nextGoalConsecutiveCount,
    bool suggestLowerHurdle = false,
  }) {
    return ReliefResult(
      kind: ReliefKind.lowerGoal,
      nextGoalConsecutiveCount: nextGoalConsecutiveCount,
      suggestLowerHurdle: suggestLowerHurdle,
    );
  }

  static ReliefResult lowerStage({
    required Stage nextStage,
    bool suggestLowerHurdle = false,
  }) {
    return ReliefResult(
      kind: ReliefKind.lowerStage,
      nextStage: nextStage,
      suggestLowerHurdle: suggestLowerHurdle,
    );
  }

  static ReliefResult continueSameAction({bool suggestLowerHurdle = false}) {
    return ReliefResult(
      kind: ReliefKind.continueSameAction,
      suggestLowerHurdle: suggestLowerHurdle,
    );
  }

  @override
  final ReliefKind kind;

  @override
  final int? nextGoalConsecutiveCount;

  @override
  final Stage? nextStage;

  @override
  final bool suggestLowerHurdle;
}
