import 'package:ayumion/shared/domain/shared_domain.dart';

/// 通知本体のタップ、または通知の「開始」。
const String reminderStartActionId = 'start';

/// 通知の「完了」。完了経路は通知になる。
const String reminderCompleteActionId = 'complete';

/// 通知から届いた操作。
enum ReminderCommandKind { open, complete }

/// どの一手の、どの予定日に対する操作か。
final class ReminderCommand {
  const ReminderCommand({
    required this.kind,
    required this.actionId,
    required this.executedOn,
  });

  final ReminderCommandKind kind;
  final int actionId;
  final CalendarDate executedOn;
}

/// 端末へ渡す1件。識別子はアクションごとに1つ。
final class ReminderDispatch {
  const ReminderDispatch({
    required this.notificationId,
    required this.title,
    required this.body,
    required this.notifyAt,
    required this.payload,
  });

  final int notificationId;
  final String title;
  final String body;

  /// UTC の瞬間。
  final DateTime notifyAt;
  final String payload;
}

/// 予定日を通知のペイロードに載せる。
String reminderPayload({
  required int actionId,
  required CalendarDate executedOn,
}) {
  return '$actionId|${executedOn.year}|${executedOn.month}|${executedOn.day}';
}

/// 通知のタップを操作に戻す。読めないペイロードは null。
ReminderCommand? reminderCommandFrom({
  required String? actionId,
  required String? payload,
}) {
  if (payload == null || payload.isEmpty) {
    return null;
  }
  final List<String> parts = payload.split('|');
  if (parts.length != 4) {
    return null;
  }
  final int? action = int.tryParse(parts[0]);
  final int? year = int.tryParse(parts[1]);
  final int? month = int.tryParse(parts[2]);
  final int? day = int.tryParse(parts[3]);
  if (action == null || year == null || month == null || day == null) {
    return null;
  }
  final CalendarDate executedOn;
  try {
    executedOn = CalendarDate(year: year, month: month, day: day);
  } on DomainInvariantException {
    return null;
  }
  return ReminderCommand(
    kind: actionId == reminderCompleteActionId
        ? ReminderCommandKind.complete
        : ReminderCommandKind.open,
    actionId: action,
    executedOn: executedOn,
  );
}

/// 端末の次の通知を、渡した一覧で置き換える。
abstract class ReminderScheduler {
  void useLabels({
    required String start,
    required String complete,
    required String channelName,
    required String channelDescription,
  });

  void setOnCommand(void Function(ReminderCommand command)? onCommand);

  Future<void> replace(List<ReminderDispatch> pending);
}
