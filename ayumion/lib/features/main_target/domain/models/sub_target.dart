import 'package:ayumion/features/main_target/domain/models/goal_consecutive_count.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'sub_target.freezed.dart';

/// メインターゲットへ向かう途中の小目標。目指す姿は空でもよい。
@freezed
class SubTarget with _$SubTarget {
  SubTarget({
    required int id,
    String? vision,
    int goalConsecutiveCount = defaultGoalConsecutiveCount,
  }) : id = requirePositiveId(id, 'サブターゲットID'),
       vision = requireOptionalText(vision, '目指す姿'),
       goalConsecutiveCount = requireAtLeast(goalConsecutiveCount, 1, '目標連続回数');

  @override
  final int id;

  @override
  final String? vision;

  @override
  final int goalConsecutiveCount;
}
