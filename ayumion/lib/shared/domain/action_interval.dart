import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'action_interval.freezed.dart';

/// 予定日を起点に次の予定を空ける日数。1は毎日。
@freezed
class ActionInterval with _$ActionInterval {
  ActionInterval({int days = 1}) : days = _require(days);

  @override
  final int days;

  static int _require(int days) {
    if (days < 1) {
      throw DomainInvariantException('実行頻度は1日以上です。');
    }
    return days;
  }
}
