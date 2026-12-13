import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';

/// 開始条件と完了条件で揃える形。
enum ConditionForm {
  /// 時刻だけ
  timeOnly,

  /// 文章だけ
  textOnly,

  /// 時刻と文章の両方
  timeAndText,
}

ConditionForm resolveConditionForm({
  required ClockTime? time,
  required String? text,
  required String label,
}) {
  if (time != null && text == null) {
    return ConditionForm.timeOnly;
  }
  if (time == null && text != null) {
    return ConditionForm.textOnly;
  }
  if (time != null && text != null) {
    return ConditionForm.timeAndText;
  }
  throw DomainInvariantException('$labelには、時刻か文章の少なくとも一方が必要です。');
}
