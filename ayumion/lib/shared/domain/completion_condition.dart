import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/condition_form.dart';
import 'package:ayumion/shared/domain/require.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'completion_condition.freezed.dart';

/// その回を完了してよい条件。時刻、文章、またはその両方。
@freezed
class CompletionCondition with _$CompletionCondition {
  CompletionCondition({this.time, String? text})
    : text = requireOptionalText(text, '完了条件') {
    resolveConditionForm(time: time, text: this.text, label: '完了条件');
  }

  @override
  final ClockTime? time;

  @override
  final String? text;

  ConditionForm get form =>
      resolveConditionForm(time: time, text: text, label: '完了条件');
}
