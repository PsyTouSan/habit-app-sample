import 'package:ayumion/shared/domain/require.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'consecutive_count.freezed.dart';

/// 区間の中で完了するたびに増える回数。
@freezed
class ConsecutiveCount with _$ConsecutiveCount {
  ConsecutiveCount({int value = 0}) : value = requireAtLeast(value, 0, '連続回数');

  @override
  final int value;
}
