import 'package:ayumion/shared/domain/require.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'allowed_miss_count.freezed.dart';

/// 連続を保ったまま許す、締め切りを過ぎた未完了の回数。初期値は1。
@freezed
class AllowedMissCount with _$AllowedMissCount {
  AllowedMissCount({int value = 1})
    : value = requireAtLeast(value, 0, '未完了許容回数');

  @override
  final int value;
}
