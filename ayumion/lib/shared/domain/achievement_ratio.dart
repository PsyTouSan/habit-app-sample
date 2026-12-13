import 'package:ayumion/shared/domain/domain_invariant_exception.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'achievement_ratio.freezed.dart';

/// 達成割合。分母が0のときは0で、分子は分母を超えない。
@freezed
class AchievementRatio with _$AchievementRatio {
  AchievementRatio({required this.numerator, required this.denominator}) {
    if (numerator < 0 || denominator < 0) {
      throw DomainInvariantException('達成割合の分子と分母は0以上です。');
    }
    if (numerator > denominator) {
      throw DomainInvariantException('達成割合の分子は分母を超えません。');
    }
  }

  @override
  final int numerator;

  @override
  final int denominator;

  double get fraction => denominator == 0 ? 0 : numerator / denominator;
}
