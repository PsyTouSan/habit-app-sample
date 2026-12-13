import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/condition_form.dart';
import 'package:ayumion/shared/domain/require.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'start_condition.freezed.dart';

/// アクションを始める条件。時刻、文章、またはその両方。
@freezed
class StartCondition with _$StartCondition {
  StartCondition({this.time, String? text})
    : text = requireOptionalText(text, '開始条件') {
    resolveConditionForm(time: time, text: this.text, label: '開始条件');
  }

  @override
  final ClockTime? time;

  @override
  final String? text;

  ConditionForm get form =>
      resolveConditionForm(time: time, text: text, label: '開始条件');
}
