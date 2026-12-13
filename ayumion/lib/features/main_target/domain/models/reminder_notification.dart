import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reminder_notification.freezed.dart';

/// アクションにつき、次に出す1件の通知。
@freezed
class ReminderNotification with _$ReminderNotification {
  ReminderNotification({
    required int id,
    required int actionId,
    required String title,
    required String body,
    required this.notifyAt,
  }) : id = requirePositiveId(id, 'リマインダー通知ID'),
       actionId = requirePositiveId(actionId, 'アクションID'),
       title = requireText(title, '通知タイトル'),
       body = requireText(body, '通知内容');

  @override
  final int id;

  @override
  final int actionId;

  @override
  final String title;

  @override
  final String body;

  @override
  final DateTime notifyAt;
}
