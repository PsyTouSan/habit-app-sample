import 'package:ayumion/shared/domain/shared_domain.dart';
import 'package:test/test.dart';

import 'support/fixtures.dart';

void main() {
  test('timed, text, and combined conditions must use the same form', () {
    expect(timedDefinition().timeRange?.duration, const Duration(minutes: 30));
    expect(textDefinition().timeRange, isNull);
    expect(
      timedDefinition(startText: '机に座ったら', endText: 'ページを閉じたら').timeRange,
      isNotNull,
    );

    expect(
      () => timedDefinition(endText: 'ページを閉じたら'),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => timedDefinition(start: clock(9), end: clock(9)),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      timedDefinition(
        start: clock(23, 30),
        end: clock(0, 30),
      ).timeRange?.crossesMidnight,
      isTrue,
    );
    expect(
      () => timedDefinition().copyWith(content: ''),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => timedDefinition(place: '   '),
      throwsA(isA<DomainInvariantException>()),
    );
  });

  test('notification lead time and clock time are mutually exclusive', () {
    expect(
      timedDefinition(
        notificationEnabled: true,
        remindLeadTime: RemindLeadTime(),
      ).remindLeadTime?.minutes,
      30,
    );
    expect(
      timedDefinition(
        notificationEnabled: true,
        notificationTime: clock(8),
      ).notificationTime,
      clock(8),
    );
    expect(
      textDefinition(
        notificationEnabled: true,
        notificationTime: clock(8),
      ).notificationTime,
      clock(8),
    );

    expect(
      () => timedDefinition(
        notificationEnabled: true,
        remindLeadTime: RemindLeadTime(),
        notificationTime: clock(8),
      ),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => timedDefinition(notificationEnabled: true),
      throwsA(isA<DomainInvariantException>()),
    );
    expect(
      () => timedDefinition(remindLeadTime: RemindLeadTime()),
      throwsA(isA<DomainInvariantException>()),
    );
    final ActionDefinition notifiedText = textDefinition(
      notificationEnabled: true,
      notificationTime: clock(8),
    );
    expect(
      () => notifiedText.copyWith(remindLeadTime: RemindLeadTime()),
      throwsA(isA<DomainInvariantException>()),
    );
  });
}
