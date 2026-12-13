import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';

/// 入力欄が満たしていない条件。
enum FieldIssue {
  /// 空ではいけない。
  required,

  /// 時刻として読めない。
  time,

  /// 日付として読めない。
  date,

  /// 1以上の整数ではない。
  atLeastOne,

  /// 0以上の整数ではない。
  atLeastZero,

  /// 開始時刻と終了時刻が同じ。
  range,

  /// 今日より前の日付。
  notBeforeToday,

  /// 進行中の区間で、いまの連続回数より小さい目標連続回数。
  belowStreak,
}

/// `HH:mm`。読めなければ null。
ClockTime? parseClock(String raw) {
  final RegExpMatch? match = RegExp(
    r'^(\d{1,2}):(\d{2})$',
  ).firstMatch(raw.trim());
  if (match == null) {
    return null;
  }
  try {
    return ClockTime(
      hour: int.parse(match.group(1)!),
      minute: int.parse(match.group(2)!),
    );
  } on DomainInvariantException {
    return null;
  }
}

/// `yyyy-mm-dd`。存在しない日は null。
CalendarDate? parseDate(String raw) {
  final RegExpMatch? match = RegExp(
    r'^(\d{4})-(\d{1,2})-(\d{1,2})$',
  ).firstMatch(raw.trim());
  if (match == null) {
    return null;
  }
  try {
    return CalendarDate(
      year: int.parse(match.group(1)!),
      month: int.parse(match.group(2)!),
      day: int.parse(match.group(3)!),
    );
  } on DomainInvariantException {
    return null;
  }
}

/// [minimum] 以上の整数。それ以外は null。
int? parseAtLeast(String raw, int minimum) {
  final int? parsed = int.tryParse(raw.trim());
  if (parsed == null || parsed < minimum) {
    return null;
  }
  return parsed;
}

/// 画面に出す時刻。
String formatClock(ClockTime time) {
  final String hour = time.hour.toString().padLeft(2, '0');
  final String minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// 画面に出す日付。
String formatDate(CalendarDate date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

/// 並べ替えの新しい位置。`ReorderableListView` の添字を渡す。
List<T> moveListItem<T>(List<T> items, int oldIndex, int newIndex) {
  final List<T> next = List<T>.of(items);
  final int target = newIndex > oldIndex ? newIndex - 1 : newIndex;
  final T item = next.removeAt(oldIndex);
  next.insert(target, item);
  return next;
}
