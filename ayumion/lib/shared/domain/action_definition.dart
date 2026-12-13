import 'package:ayumion/shared/domain/action_interval.dart';
import 'package:ayumion/shared/domain/action_time_range.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/completion_condition.dart';
import 'package:ayumion/shared/domain/condition_form.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:ayumion/shared/domain/remind_lead_time.dart';
import 'package:ayumion/shared/domain/require.dart';
import 'package:ayumion/shared/domain/start_condition.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'action_definition.freezed.dart';

/// アクションの版の中身。編集時は一部ではなく、一式を置き換える。
@freezed
class ActionDefinition with _$ActionDefinition {
  ActionDefinition({
    required this.startCondition,
    required this.completionCondition,
    String? place,
    required this.interval,
    required String content,
    required this.notificationEnabled,
    this.remindLeadTime,
    this.notificationTime,
  }) : place = requireOptionalText(place, '場所'),
       content = requireText(content, '行動内容') {
    if (startCondition.form != completionCondition.form) {
      throw DomainInvariantException(
        '開始条件と完了条件は、時刻どうし、文章どうし、または両方に時刻と文章がある形だけです。',
      );
    }
    _validateNotification();
    if (startCondition.form != ConditionForm.textOnly) {
      ActionTimeRange(
        start: startCondition.time!,
        end: completionCondition.time!,
      );
    }
  }

  @override
  final StartCondition startCondition;

  @override
  final CompletionCondition completionCondition;

  @override
  final String? place;

  @override
  final ActionInterval interval;

  @override
  final String content;

  @override
  final bool notificationEnabled;

  @override
  final RemindLeadTime? remindLeadTime;

  @override
  final ClockTime? notificationTime;

  /// 時刻を持つ定義の実施時間帯。文章だけの定義では null。
  ActionTimeRange? get timeRange {
    if (startCondition.form == ConditionForm.textOnly) {
      return null;
    }
    return ActionTimeRange(
      start: startCondition.time!,
      end: completionCondition.time!,
    );
  }

  void _validateNotification() {
    final bool hasLead = remindLeadTime != null;
    final bool hasClock = notificationTime != null;
    if (!notificationEnabled) {
      if (hasLead || hasClock) {
        throw DomainInvariantException('通知をオフにするときは、通知先行時間と通知時間を空にします。');
      }
      return;
    }
    if (hasLead == hasClock) {
      throw DomainInvariantException('通知先行時間と通知時間は、どちらか一方だけ設定できます。');
    }
    if (startCondition.form == ConditionForm.textOnly && hasLead) {
      throw DomainInvariantException('開始条件が文章だけのときは、通知時間だけを設定できます。');
    }
  }
}
