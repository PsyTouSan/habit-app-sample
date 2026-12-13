import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'clock_time.freezed.dart';

/// 日付を持たない時刻。時と分だけを持つ。
@freezed
class ClockTime with _$ClockTime {
  ClockTime({required int hour, required int minute})
    : hour = _requireHour(hour),
      minute = _requireMinute(minute);

  @override
  final int hour;

  @override
  final int minute;

  int get minutesFromMidnight => hour * 60 + minute;

  static int _requireHour(int hour) {
    if (hour < 0 || hour > 23) {
      throw DomainInvariantException('時刻は0時00分から23時59分までです。');
    }
    return hour;
  }

  static int _requireMinute(int minute) {
    if (minute < 0 || minute > 59) {
      throw DomainInvariantException('時刻は0時00分から23時59分までです。');
    }
    return minute;
  }
}
