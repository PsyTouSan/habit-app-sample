import 'package:ayumion/features/main_target/domain/models/reminder_notification.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'action.freezed.dart';

/// ある区間で繰り返す1種類の行動。
@freezed
class Action with _$Action {
  Action({
    required int id,
    required this.startOn,
    required this.definition,
    CalendarDate? scheduleAnchorOn,
    this.reminder,
  }) : id = requirePositiveId(id, 'アクションID'),
       scheduleAnchorOn = scheduleAnchorOn == startOn
           ? null
           : scheduleAnchorOn {
    if (reminder != null && reminder!.actionId != this.id) {
      throw DomainInvariantException('リマインダー通知は、そのアクションのものです。');
    }
    if (!definition.notificationEnabled && reminder != null) {
      throw DomainInvariantException('通知をオフにしたアクションに、リマインダー通知は作れません。');
    }
  }

  @override
  final int id;

  /// 実際に始めた日（予定）。メインターゲットの開始日は段1のこの値。
  @override
  final CalendarDate startOn;

  @override
  final ActionDefinition definition;

  /// 予定計算の起点日。[startOn] と同じなら null として持つ。
  @override
  final CalendarDate? scheduleAnchorOn;

  @override
  final ReminderNotification? reminder;

  /// 予定日を数える起点。これより前の日は予定日にしない。
  CalendarDate get anchorOn => scheduleAnchorOn ?? startOn;
}
