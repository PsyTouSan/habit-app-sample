import 'package:ayumion/shared/domain/action_interval.dart';
import 'package:ayumion/shared/domain/action_time_range.dart';
import 'package:ayumion/shared/domain/calendar_date.dart';
import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:ayumion/shared/domain/schedule_math.dart';

/// 時刻が揃わないときは null。文章だけのアクションには使わない。
TimedSchedule? tryTimedSchedule({
  required int actionId,
  required CalendarDate startOn,
  required int intervalDays,
  required ClockTime start,
  required ClockTime end,
}) {
  try {
    return TimedSchedule(
      actionId: actionId,
      startOn: startOn,
      interval: ActionInterval(days: intervalDays),
      timeRange: ActionTimeRange(start: start, end: end),
    );
  } on DomainInvariantException {
    return null;
  }
}
