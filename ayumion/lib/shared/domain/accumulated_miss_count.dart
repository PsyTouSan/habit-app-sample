import 'package:ayumion/shared/domain/require.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'accumulated_miss_count.freezed.dart';

/// 連続回数を維持しているあいだの、締め切りを過ぎた未完了の数。
@freezed
class AccumulatedMissCount with _$AccumulatedMissCount {
  AccumulatedMissCount({int value = 0})
    : value = requireAtLeast(value, 0, '未完了連続回数');

  @override
  final int value;
}
