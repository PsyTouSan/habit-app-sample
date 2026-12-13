import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'calendar_date.freezed.dart';

/// 時刻を持たない日付。予定日と実行日に使う。
@freezed
class CalendarDate with _$CalendarDate {
  CalendarDate({required this.year, required this.month, required this.day}) {
    _validate(year, month, day);
  }

  @override
  final int year;

  @override
  final int month;

  @override
  final int day;

  static void _validate(int year, int month, int day) {
    try {
      final DateTime date = DateTime(year, month, day);
      if (date.year != year || date.month != month || date.day != day) {
        throw DomainInvariantException('存在しない日付です。');
      }
    } on ArgumentError {
      throw DomainInvariantException('存在しない日付です。');
    }
  }
}
