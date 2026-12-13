import 'package:ayumion/shared/domain/shared_domain.dart';

/// 提案シートに出す、未保存の調整。
enum ReliefAdjustmentKind {
  /// 実施時間帯を半分の長さにする。
  shorterTime,

  /// 実行頻度を7日おきにする。
  slowerPace,
}

/// いまの定義から作った、まだ保存しない案。
final class ReliefAdjustment {
  const ReliefAdjustment({required this.kind, required this.draft});

  final ReliefAdjustmentKind kind;
  final ActionDefinition draft;
}

/// 区間の救済が重なったとき、編集画面へ渡す案を作る。
///
/// 定義は変えない。半分にしても1分未満、または開始と終了が一致する時間帯は出さない。
/// すでに7日以上の間隔なら、週1回の案は出さない。
final class ReliefSuggester {
  const ReliefSuggester();

  List<ReliefAdjustment> suggest(ActionDefinition definition) {
    final List<ReliefAdjustment> adjustments = <ReliefAdjustment>[];
    final ActionDefinition? shorter = _shorterTime(definition);
    if (shorter != null) {
      adjustments.add(
        ReliefAdjustment(
          kind: ReliefAdjustmentKind.shorterTime,
          draft: shorter,
        ),
      );
    }
    final ActionDefinition? slower = _slowerPace(definition);
    if (slower != null) {
      adjustments.add(
        ReliefAdjustment(kind: ReliefAdjustmentKind.slowerPace, draft: slower),
      );
    }
    return adjustments;
  }

  ActionDefinition? _shorterTime(ActionDefinition definition) {
    final ActionTimeRange? range = definition.timeRange;
    if (range == null) {
      return null;
    }
    final int halfMinutes = range.duration.inMinutes ~/ 2;
    if (halfMinutes < 1) {
      return null;
    }
    final int endMinutes =
        (range.start.minutesFromMidnight + halfMinutes) % (24 * 60);
    final ClockTime end = ClockTime(
      hour: endMinutes ~/ 60,
      minute: endMinutes % 60,
    );
    if (end.minutesFromMidnight == range.start.minutesFromMidnight) {
      return null;
    }
    return definition.copyWith(
      completionCondition: CompletionCondition(
        time: end,
        text: definition.completionCondition.text,
      ),
    );
  }

  ActionDefinition? _slowerPace(ActionDefinition definition) {
    if (definition.interval.days >= 7) {
      return null;
    }
    return definition.copyWith(interval: ActionInterval(days: 7));
  }
}
