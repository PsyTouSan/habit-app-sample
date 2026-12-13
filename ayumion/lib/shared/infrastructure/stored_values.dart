import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:ayumion/shared/infrastructure/persistence_exception.dart';

/// 日付を時刻なしの文字列にする。タイムゾーンで日がずれない。
abstract final class StoredCalendarDate {
  static String encode(CalendarDate date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static CalendarDate decode(String value) {
    final List<String> parts = value.split('-');
    if (parts.length != 3) {
      throw PersistenceException('日付の形式が不正です。');
    }
    return CalendarDate(
      year: _int(parts[0], '日付'),
      month: _int(parts[1], '日付'),
      day: _int(parts[2], '日付'),
    );
  }
}

/// 時と分だけを持つ時刻。
abstract final class StoredClockTime {
  static String? encode(ClockTime? time) {
    if (time == null) {
      return null;
    }
    final String hour = time.hour.toString().padLeft(2, '0');
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static ClockTime? decode(String? value) {
    if (value == null) {
      return null;
    }
    final List<String> parts = value.split(':');
    if (parts.length != 2) {
      throw PersistenceException('時刻の形式が不正です。');
    }
    return ClockTime(hour: _int(parts[0], '時刻'), minute: _int(parts[1], '時刻'));
  }
}

/// 通知時刻。ISO-8601 のまま往復し、UTC とローカルを崩さない。
abstract final class StoredDateTime {
  static String encode(DateTime value) => value.toIso8601String();

  static DateTime decode(String value) => DateTime.parse(value);
}

/// 状態は列挙名で保存する。
abstract final class StoredEnums {
  static TargetStatus targetStatus(String value) {
    return _byName(TargetStatus.values, value, 'ターゲット状態');
  }

  static ScheduledActionStatus scheduledStatus(String value) {
    return _byName(ScheduledActionStatus.values, value, '予定アクション状態');
  }

  static ActionCompletionPath completionPath(String value) {
    return _byName(ActionCompletionPath.values, value, '完了経路');
  }
}

/// アクション定義の埋め込み列。テーブルにはしない。
final class StoredActionDefinition {
  const StoredActionDefinition({
    required this.startTime,
    required this.startText,
    required this.completionTime,
    required this.completionText,
    required this.place,
    required this.intervalDays,
    required this.content,
    required this.notificationEnabled,
    required this.remindLeadMinutes,
    required this.notificationTime,
  });

  factory StoredActionDefinition.fromDomain(ActionDefinition definition) {
    return StoredActionDefinition(
      startTime: StoredClockTime.encode(definition.startCondition.time),
      startText: definition.startCondition.text,
      completionTime: StoredClockTime.encode(
        definition.completionCondition.time,
      ),
      completionText: definition.completionCondition.text,
      place: definition.place,
      intervalDays: definition.interval.days,
      content: definition.content,
      notificationEnabled: definition.notificationEnabled,
      remindLeadMinutes: definition.remindLeadTime?.minutes,
      notificationTime: StoredClockTime.encode(definition.notificationTime),
    );
  }

  final String? startTime;
  final String? startText;
  final String? completionTime;
  final String? completionText;
  final String? place;
  final int intervalDays;
  final String content;
  final bool notificationEnabled;
  final int? remindLeadMinutes;
  final String? notificationTime;

  ActionDefinition toDomain() {
    return ActionDefinition(
      startCondition: StartCondition(
        time: StoredClockTime.decode(startTime),
        text: startText,
      ),
      completionCondition: CompletionCondition(
        time: StoredClockTime.decode(completionTime),
        text: completionText,
      ),
      place: place,
      interval: ActionInterval(days: intervalDays),
      content: content,
      notificationEnabled: notificationEnabled,
      remindLeadTime: remindLeadMinutes == null
          ? null
          : RemindLeadTime(minutes: remindLeadMinutes!),
      notificationTime: StoredClockTime.decode(notificationTime),
    );
  }
}

int _int(String value, String label) {
  final int? parsed = int.tryParse(value);
  if (parsed == null) {
    throw PersistenceException('$labelの形式が不正です。');
  }
  return parsed;
}

T _byName<T extends Enum>(List<T> values, String name, String label) {
  for (final T value in values) {
    if (value.name == name) {
      return value;
    }
  }
  throw PersistenceException('$labelが不正です。');
}
