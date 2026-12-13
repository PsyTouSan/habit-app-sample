import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'current_state.freezed.dart';

/// メインターゲットの到達度。保存せず、その都度組み立てる。
@freezed
class CurrentState with _$CurrentState {
  CurrentState({
    required int mainTargetId,
    required this.consecutiveCount,
    required this.stage,
    required this.achievementRatio,
  }) : mainTargetId = requirePositiveId(mainTargetId, 'メインターゲットID');

  @override
  final int mainTargetId;

  @override
  final ConsecutiveCount consecutiveCount;

  @override
  final Stage stage;

  @override
  final AchievementRatio achievementRatio;
}
