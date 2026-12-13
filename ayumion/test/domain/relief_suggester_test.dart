import 'package:ayumion/features/main_target/index.dart';
import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

void main() {
  const ReliefSuggester suggester = ReliefSuggester();

  test(
    'a 30 minute range becomes 15 minutes and a daily pace becomes weekly',
    () {
      final List<ReliefAdjustment> adjustments = suggester.suggest(
        timedDefinition(),
      );

      expect(adjustments, hasLength(2));
      expect(adjustments.first.kind, ReliefAdjustmentKind.shorterTime);
      expect(adjustments.first.draft.timeRange!.start, clock(9));
      expect(adjustments.first.draft.timeRange!.end, clock(9, 15));
      expect(adjustments.first.draft.interval.days, 1);
      expect(adjustments.last.kind, ReliefAdjustmentKind.slowerPace);
      expect(adjustments.last.draft.interval.days, 7);
      expect(adjustments.last.draft.timeRange!.end, clock(9, 30));
    },
  );

  test('a text-only action has no shorter time', () {
    final List<ReliefAdjustment> adjustments = suggester.suggest(
      textDefinition(),
    );

    expect(adjustments, hasLength(1));
    expect(adjustments.single.kind, ReliefAdjustmentKind.slowerPace);
    expect(adjustments.single.draft.interval.days, 7);
    expect(adjustments.single.draft.timeRange, isNull);
  });

  test('an interval of 7 days has no weekly choice', () {
    final List<ReliefAdjustment> adjustments = suggester.suggest(
      timedDefinition().copyWith(interval: ActionInterval(days: 7)),
    );

    expect(adjustments, hasLength(1));
    expect(adjustments.single.kind, ReliefAdjustmentKind.shorterTime);
    expect(adjustments.single.draft.interval.days, 7);
  });

  test('a one minute weekly range has no easier draft', () {
    expect(
      suggester.suggest(
        timedDefinition(
          start: clock(9),
          end: clock(9, 1),
        ).copyWith(interval: ActionInterval(days: 7)),
      ),
      isEmpty,
    );
  });

  test('an overnight range keeps half of its duration', () {
    final ReliefAdjustment shorter = suggester
        .suggest(timedDefinition(start: clock(23, 30), end: clock(0, 30)))
        .first;

    expect(shorter.draft.timeRange!.start, clock(23, 30));
    expect(shorter.draft.timeRange!.end, clock(0));
  });
}
