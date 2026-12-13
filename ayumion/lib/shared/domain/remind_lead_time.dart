import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'remind_lead_time.freezed.dart';

/// 開始時刻の何分前に通知するか。初期値は30分。
@freezed
class RemindLeadTime with _$RemindLeadTime {
  RemindLeadTime({int minutes = 30}) : minutes = _require(minutes);

  @override
  final int minutes;

  static int _require(int minutes) {
    if (minutes < 0) {
      throw DomainInvariantException('通知先行時間は0分以上です。');
    }
    return minutes;
  }
}
