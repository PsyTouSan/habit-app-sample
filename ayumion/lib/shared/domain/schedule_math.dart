import 'package:ayumion/shared/domain/action_definition.dart';
import 'package:ayumion/shared/domain/action_interval.dart';
import 'package:ayumion/shared/domain/action_time_range.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';

/// 1970-01-01 からの日数。日付の足し算と比較に使う。
int calendarDayNumber(CalendarDate date) {
  final DateTime utc = DateTime.utc(date.year, date.month, date.day);
  return utc.difference(DateTime.utc(1970, 1, 1)).inDays;
}

/// 手前の区間が占める日数。目標連続回数と実行頻度の日数の積。
final class ActionStartSpan {
  const ActionStartSpan({
    required this.goalConsecutiveCount,
    required this.intervalDays,
  });

  final int goalConsecutiveCount;
  final int intervalDays;
}

/// 段2以降の初期開始日。段1の開始日に、手前の区間が占める日数を足す。
CalendarDate defaultLaterActionStartOn({
  required CalendarDate firstStartOn,
  required List<ActionStartSpan> preceding,
}) {
  var days = 0;
  for (final ActionStartSpan span in preceding) {
    days += span.goalConsecutiveCount * span.intervalDays;
  }
  return plusCalendarDays(firstStartOn, days);
}

/// 日付に日数を足す。負の日数では戻る。
CalendarDate plusCalendarDays(CalendarDate date, int days) {
  final DateTime shifted = DateTime.utc(
    date.year,
    date.month,
    date.day,
  ).add(Duration(days: days));
  return CalendarDate(
    year: shifted.year,
    month: shifted.month,
    day: shifted.day,
  );
}

/// 次の予定日。完了した日は起点にせず、予定日に実行頻度の日数を足す。
CalendarDate nextScheduledDate({
  required CalendarDate scheduledOn,
  required ActionInterval interval,
}) {
  return plusCalendarDays(scheduledOn, interval.days);
}

/// [from] 以降で、開始日と実行頻度に合う最初の予定日。
CalendarDate firstScheduledOnOrAfter({
  required CalendarDate startOn,
  required ActionInterval interval,
  required CalendarDate from,
}) {
  final int start = calendarDayNumber(startOn);
  final int origin = calendarDayNumber(from);
  if (origin <= start) {
    return startOn;
  }
  final int elapsed = origin - start;
  final int remainder = elapsed % interval.days;
  if (remainder == 0) {
    return from;
  }
  return plusCalendarDays(startOn, elapsed + (interval.days - remainder));
}

/// [from] から [through] まで、両端を含む予定日。
List<CalendarDate> scheduledDatesThrough({
  required CalendarDate startOn,
  required ActionInterval interval,
  required CalendarDate from,
  required CalendarDate through,
}) {
  if (calendarDayNumber(through) < calendarDayNumber(from)) {
    return const <CalendarDate>[];
  }
  final List<CalendarDate> dates = <CalendarDate>[];
  CalendarDate cursor = firstScheduledOnOrAfter(
    startOn: startOn,
    interval: interval,
    from: from,
  );
  while (calendarDayNumber(cursor) <= calendarDayNumber(through)) {
    if (calendarDayNumber(cursor) >= calendarDayNumber(from)) {
      dates.add(cursor);
    }
    cursor = nextScheduledDate(scheduledOn: cursor, interval: interval);
  }
  return dates;
}

/// 利用者のタイムゾーンにおける壁時計を、UTC の瞬間に変換する。
DateTime wallClockToUtc(CalendarDate date, ClockTime time, Duration utcOffset) {
  final DateTime wall = DateTime.utc(
    date.year,
    date.month,
    date.day,
    time.hour,
    time.minute,
  );
  return wall.subtract(utcOffset);
}

/// UTC の瞬間を、利用者のタイムゾーンの日付にする。
CalendarDate calendarDateAt(DateTime instant, Duration utcOffset) {
  final DateTime wall = instant.toUtc().add(utcOffset);
  return CalendarDate(year: wall.year, month: wall.month, day: wall.day);
}

ClockTime clockFromMinutes(int minutesFromMidnight) {
  return ClockTime(
    hour: minutesFromMidnight ~/ 60,
    minute: minutesFromMidnight % 60,
  );
}

/// 締切の UTC 瞬間。
///
/// 時刻があるアクションは、属する日の 24:00 に所要時間を足す。
/// 文章だけのアクションは、属する日をタイムゾーン上で跨いだ瞬間。
DateTime deadlineUtc({
  required CalendarDate executedOn,
  required ActionDefinition definition,
  required Duration utcOffset,
}) {
  final DateTime midnight = wallClockToUtc(
    plusCalendarDays(executedOn, 1),
    ClockTime(hour: 0, minute: 0),
    utcOffset,
  );
  final ActionTimeRange? range = definition.timeRange;
  if (range == null) {
    return midnight;
  }
  return midnight.add(range.duration);
}

/// その予定日を、未完了として数えてよいか。
///
/// 日をまたがない行動は、日付が変わった時点で未完了にする。
/// 日をまたぐ行動は、終了時刻を含む締切まで未完了にしない。
bool scheduledDayHasPassed({
  required CalendarDate date,
  required ActionDefinition definition,
  required CalendarDate today,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  final ActionTimeRange? range = definition.timeRange;
  if (range != null && range.crossesMidnight) {
    return isPastDeadline(
      executedOn: date,
      definition: definition,
      nowUtc: nowUtc,
      utcOffset: utcOffset,
    );
  }
  return calendarDayNumber(date) < calendarDayNumber(today);
}

/// [nowUtc] が締切以降なら true。締切ちょうども過ぎたものとして扱う。
bool isPastDeadline({
  required CalendarDate executedOn,
  required ActionDefinition definition,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  return !nowUtc.isBefore(
    deadlineUtc(
      executedOn: executedOn,
      definition: definition,
      utcOffset: utcOffset,
    ),
  );
}

/// その予定日に出す通知の UTC 瞬間。通知オフでは呼ばない。
DateTime notificationUtc({
  required ActionDefinition definition,
  required CalendarDate executedOn,
  required Duration utcOffset,
}) {
  final int? leadMinutes = definition.remindLeadTime?.minutes;
  if (leadMinutes != null) {
    final ActionTimeRange? range = definition.timeRange;
    if (range == null) {
      throw DomainInvariantException('開始条件が文章だけのときは、通知時間だけを設定できます。');
    }
    return wallClockToUtc(
      executedOn,
      range.start,
      utcOffset,
    ).subtract(Duration(minutes: leadMinutes));
  }
  final ClockTime? notificationTime = definition.notificationTime;
  if (notificationTime == null) {
    throw DomainInvariantException('通知をオフにするときは、通知先行時間と通知時間を空にします。');
  }
  return wallClockToUtc(executedOn, notificationTime, utcOffset);
}

/// 次に出す通知の予定日と、その UTC 瞬間。
final class NotificationMoment {
  const NotificationMoment({required this.executedOn, required this.notifyAt});

  final CalendarDate executedOn;
  final DateTime notifyAt;
}

/// いま以降で、次に出せる通知。通知オフなら null。
NotificationMoment? nextNotificationMoment({
  required CalendarDate startOn,
  required ActionDefinition definition,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  if (!definition.notificationEnabled) {
    return null;
  }
  final int leadMinutes = definition.remindLeadTime?.minutes ?? 0;
  final int leadDays = leadMinutes ~/ (24 * 60) + 1;
  final CalendarDate today = calendarDateAt(nowUtc, utcOffset);
  final CalendarDate searchFrom = plusCalendarDays(today, -leadDays);
  CalendarDate date = firstScheduledOnOrAfter(
    startOn: startOn,
    interval: definition.interval,
    from: calendarDayNumber(searchFrom) < calendarDayNumber(startOn)
        ? startOn
        : searchFrom,
  );
  for (var guard = 0; guard < 10000; guard++) {
    final DateTime at = notificationUtc(
      definition: definition,
      executedOn: date,
      utcOffset: utcOffset,
    );
    if (!at.isBefore(nowUtc)) {
      return NotificationMoment(executedOn: date, notifyAt: at);
    }
    date = nextScheduledDate(scheduledOn: date, interval: definition.interval);
  }
  throw DomainInvariantException('次の通知時刻を決められません。');
}

/// いま以降で、次に出せる通知の UTC 瞬間。通知オフなら null。
DateTime? nextNotificationUtc({
  required CalendarDate startOn,
  required ActionDefinition definition,
  required DateTime nowUtc,
  required Duration utcOffset,
}) {
  return nextNotificationMoment(
    startOn: startOn,
    definition: definition,
    nowUtc: nowUtc,
    utcOffset: utcOffset,
  )?.notifyAt;
}

/// 時刻を持つアクションの周期。文章だけのアクションは作らない。
final class TimedSchedule {
  const TimedSchedule({
    required this.actionId,
    required this.startOn,
    required this.interval,
    required this.timeRange,
  });

  final int actionId;
  final CalendarDate startOn;
  final ActionInterval interval;
  final ActionTimeRange timeRange;
}

/// 文章だけの定義は null。時間の重なり制約の対象外。
TimedSchedule? timedScheduleOf({
  required int actionId,
  required CalendarDate startOn,
  required ActionDefinition definition,
}) {
  final ActionTimeRange? range = definition.timeRange;
  if (range == null) {
    return null;
  }
  return TimedSchedule(
    actionId: actionId,
    startOn: startOn,
    interval: definition.interval,
    timeRange: range,
  );
}

/// 重なっているかと、同じ長さで空いている開始時刻。
final class ScheduleConflict {
  const ScheduleConflict({
    required this.overlaps,
    required this.candidateStarts,
  });

  final bool overlaps;
  final List<ClockTime> candidateStarts;
}

/// 提案中の時間帯が、他の時刻指定アクションと周期的に重なるかを判定する。
///
/// 端を共有するだけの時間帯は重ならない。1分でも重なれば重なる。
/// 候補は、提案と同じ長さで重ならない開始時刻を、0時から最大 [candidateLimit] 件。
ScheduleConflict evaluateScheduleConflict({
  required TimedSchedule proposed,
  required List<TimedSchedule> others,
  int candidateLimit = 3,
}) {
  final bool overlaps = others.any(
    (TimedSchedule other) => schedulesOverlap(proposed, other),
  );
  return ScheduleConflict(
    overlaps: overlaps,
    candidateStarts: candidateStartsFor(
      proposed: proposed,
      others: others,
      limit: candidateLimit,
    ),
  );
}

/// 同じアクション同士は重なりの対象にしない。将来どこかで1分でも重なれば true。
bool schedulesOverlap(TimedSchedule left, TimedSchedule right) {
  if (left.actionId == right.actionId) {
    return false;
  }
  final List<_MinuteSpan> leftSpans = _spansOf(left.timeRange);
  final List<_MinuteSpan> rightSpans = _spansOf(right.timeRange);
  for (final _MinuteSpan leftSpan in leftSpans) {
    for (final _MinuteSpan rightSpan in rightSpans) {
      if (!_minutesOverlap(leftSpan, rightSpan)) {
        continue;
      }
      final int delta =
          calendarDayNumber(right.startOn) -
          calendarDayNumber(left.startOn) +
          rightSpan.dayOffset -
          leftSpan.dayOffset;
      if (_periodicDaysMeet(left.interval.days, right.interval.days, delta)) {
        return true;
      }
    }
  }
  return false;
}

List<ClockTime> candidateStartsFor({
  required TimedSchedule proposed,
  required List<TimedSchedule> others,
  int limit = 3,
}) {
  final int duration = proposed.timeRange.duration.inMinutes;
  final int proposedStart = proposed.timeRange.start.minutesFromMidnight;
  final List<ClockTime> starts = <ClockTime>[];
  for (var minute = 0; minute < 24 * 60; minute++) {
    if (minute == proposedStart) {
      continue;
    }
    final ActionTimeRange? range = _rangeFromStart(minute, duration);
    if (range == null) {
      continue;
    }
    final TimedSchedule trial = TimedSchedule(
      actionId: proposed.actionId,
      startOn: proposed.startOn,
      interval: proposed.interval,
      timeRange: range,
    );
    final bool blocked = others.any(
      (TimedSchedule other) => schedulesOverlap(trial, other),
    );
    if (!blocked) {
      starts.add(range.start);
      if (starts.length == limit) {
        break;
      }
    }
  }
  return starts;
}

final class _MinuteSpan {
  const _MinuteSpan(this.dayOffset, this.startMinute, this.endMinute);

  final int dayOffset;
  final int startMinute;
  final int endMinute;
}

List<_MinuteSpan> _spansOf(ActionTimeRange range) {
  final int start = range.start.minutesFromMidnight;
  final int end = range.end.minutesFromMidnight;
  if (!range.crossesMidnight) {
    return <_MinuteSpan>[_MinuteSpan(0, start, end)];
  }
  final List<_MinuteSpan> spans = <_MinuteSpan>[_MinuteSpan(0, start, 24 * 60)];
  if (end > 0) {
    spans.add(_MinuteSpan(1, 0, end));
  }
  return spans;
}

bool _minutesOverlap(_MinuteSpan left, _MinuteSpan right) {
  return left.startMinute < right.endMinute &&
      right.startMinute < left.endMinute;
}

/// n * leftDays - m * rightDays = delta を、n >= 0 かつ m >= 0 で満たせるか。
bool _periodicDaysMeet(int leftDays, int rightDays, int delta) {
  return delta % _gcd(leftDays, rightDays) == 0;
}

int _gcd(int left, int right) {
  var a = left.abs();
  var b = right.abs();
  while (b != 0) {
    final int next = a % b;
    a = b;
    b = next;
  }
  return a;
}

ActionTimeRange? _rangeFromStart(int startMinute, int durationMinutes) {
  if (durationMinutes <= 0 || durationMinutes >= 24 * 60) {
    return null;
  }
  final int end = startMinute + durationMinutes;
  final ClockTime start = clockFromMinutes(startMinute);
  if (end < 24 * 60) {
    return ActionTimeRange(start: start, end: clockFromMinutes(end));
  }
  final int wrapped = end - 24 * 60;
  if (wrapped == startMinute) {
    return null;
  }
  return ActionTimeRange(start: start, end: clockFromMinutes(wrapped));
}
