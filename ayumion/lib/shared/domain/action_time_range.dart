import 'package:ayumion/shared/domain/clock_time.dart';
import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'action_time_range.freezed.dart';

/// 開始時刻から終了時刻までの実施時間帯。
///
/// 終了が開始より時計の上で前なら、日をまたぐ。属する日は開始時刻の日。
@freezed
class ActionTimeRange with _$ActionTimeRange {
  ActionTimeRange({required this.start, required this.end}) {
    if (start.minutesFromMidnight == end.minutesFromMidnight) {
      throw DomainInvariantException('実施時間帯の開始時刻と終了時刻を同じにはできません。');
    }
  }

  @override
  final ClockTime start;

  @override
  final ClockTime end;

  bool get crossesMidnight =>
      end.minutesFromMidnight < start.minutesFromMidnight;

  Duration get duration {
    final int startMinutes = start.minutesFromMidnight;
    final int endMinutes = end.minutesFromMidnight;
    final int minutes = crossesMidnight
        ? (24 * 60 - startMinutes) + endMinutes
        : endMinutes - startMinutes;
    return Duration(minutes: minutes);
  }
}
