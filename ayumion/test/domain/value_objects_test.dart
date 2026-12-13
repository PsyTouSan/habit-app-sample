import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

void main() {
  test('calendar date rejects dates that do not exist', () {
    expect(
      CalendarDate(year: 2024, month: 2, day: 29),
      CalendarDate(year: 2024, month: 2, day: 29),
    );
    expect(
      () => CalendarDate(year: 2023, month: 2, day: 29),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => CalendarDate(year: 1900, month: 2, day: 29),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => CalendarDate(year: 2026, month: 13, day: 1),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => CalendarDate(year: 2026, month: 0, day: 1),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('clock time keeps hours and minutes inside a day', () {
    final ClockTime time = ClockTime(hour: 23, minute: 30);
    expect(time.minutesFromMidnight, 23 * 60 + 30);
    expect(
      () => ClockTime(hour: 24, minute: 0),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => ClockTime(hour: 9, minute: 60),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => time.copyWith(minute: -1),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test(
    'stage, interval, counts, and lead time reject values below their floor',
    () {
      expect(Stage(value: 1).value, 1);
      expect(() => Stage(value: 0), throwsA(isA<DomainInvariantException>()));
      expect(
        () => Stage(value: 2).copyWith(value: 0),
        throwsA(isA<DomainInvariantException>()),
      );

      expect(ActionInterval().days, 1);
      expect(
        () => ActionInterval(days: 0),
        throwsA(isA<DomainInvariantException>()),
      );

      expect(RemindLeadTime().minutes, 30);
      expect(RemindLeadTime(minutes: 0).minutes, 0);
      expect(
        () => RemindLeadTime(minutes: -1),
        throwsA(isA<DomainInvariantException>()),
      );

      expect(ConsecutiveCount().value, 0);
      expect(AllowedMissCount().value, 1);
      expect(AccumulatedMissCount().value, 0);
      expect(
        () => ConsecutiveCount(value: -1),
        throwsA(isA<DomainInvariantException>()),
      );
      expect(
        () => AllowedMissCount(value: -1),
        throwsA(isA<DomainInvariantException>()),
      );
      expect(
        () => AccumulatedMissCount().copyWith(value: -1),
        throwsA(isA<DomainInvariantException>()),
      );
    },
  );

  test('achievement ratio stays at zero when the denominator is zero', () {
    final AchievementRatio empty = AchievementRatio(
      numerator: 0,
      denominator: 0,
    );
    expect(empty.fraction, 0);
    expect(AchievementRatio(numerator: 1, denominator: 2).fraction, 0.5);
    expect(
      () => AchievementRatio(numerator: 1, denominator: 0),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => AchievementRatio(numerator: -1, denominator: 2),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test(
    'action time range allows overnight windows and rejects zero length',
    () {
      final ActionTimeRange sameDay = ActionTimeRange(
        start: ClockTime(hour: 9, minute: 0),
        end: ClockTime(hour: 10, minute: 0),
      );
      expect(sameDay.crossesMidnight, isFalse);
      expect(sameDay.duration, const Duration(hours: 1));

      final ActionTimeRange overnight = ActionTimeRange(
        start: ClockTime(hour: 23, minute: 30),
        end: ClockTime(hour: 0, minute: 30),
      );
      expect(overnight.crossesMidnight, isTrue);
      expect(overnight.duration, const Duration(hours: 1));

      expect(
        () => ActionTimeRange(
          start: ClockTime(hour: 9, minute: 0),
          end: ClockTime(hour: 9, minute: 0),
        ),
        throwsA(isA<DomainInvariantException>()),
      );
    },
  );

  test('start and completion conditions need a time, text, or both', () {
    expect(
      StartCondition(time: ClockTime(hour: 9, minute: 0)).form,
      ConditionForm.timeOnly,
    );
    expect(StartCondition(text: ' 家を出たら ').text, '家を出たら');
    expect(
      StartCondition(time: ClockTime(hour: 9, minute: 0), text: '机に座ったら').form,
      ConditionForm.timeAndText,
    );
    expect(() => StartCondition(), throwsA(isA<DomainInvariantException>()));
    expect(
      () => CompletionCondition(text: '   '),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => StartCondition(
        time: ClockTime(hour: 9, minute: 0),
      ).copyWith(time: null),
      throwsA(isA<DomainInvariantException>()),
    );
  });
}
