import 'package:ayumion/features/scheduled_session/domain/models/scheduled_session.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';

/// 起動時に開く予定。null ならホーム。
///
/// 着手中、または実施時間帯の途中なら、その予定の識別子。
int? launchSessionIdAt({
  required DateTime nowUtc,
  required List<ScheduledSession> sessions,
  required Duration utcOffset,
}) {
  final List<ScheduledSession> ordered = sessions.toList()
    ..sort((ScheduledSession left, ScheduledSession right) {
      final int byDate = calendarDayNumber(
        left.executedOn,
      ).compareTo(calendarDayNumber(right.executedOn));
      if (byDate != 0) {
        return byDate;
      }
      return left.id.compareTo(right.id);
    });
  for (final ScheduledSession session in ordered) {
    if (session.status == ScheduledActionStatus.started) {
      return session.id;
    }
  }
  for (final ScheduledSession session in ordered) {
    if (session.status == ScheduledActionStatus.completed) {
      continue;
    }
    final ActionTimeRange? range = session.definition.timeRange;
    if (range == null) {
      continue;
    }
    final DateTime start = wallClockToUtc(
      session.executedOn,
      range.start,
      utcOffset,
    );
    final DateTime end = start.add(range.duration);
    if (!nowUtc.isBefore(start) && nowUtc.isBefore(end)) {
      return session.id;
    }
  }
  return null;
}
