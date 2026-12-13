import 'package:ayumion/shared/domain/domain_invariant_exception.dart';

int requireAtLeast(int value, int minimum, String label) {
  if (value < minimum) {
    throw DomainInvariantException('$labelは$minimum以上です。');
  }
  return value;
}

int requirePositiveId(int id, String label) {
  return requireAtLeast(id, 1, label);
}

String requireText(String value, String label) {
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    throw DomainInvariantException('$labelは空にできません。');
  }
  return trimmed;
}

String? requireOptionalText(String? value, String label) {
  if (value == null) {
    return null;
  }
  return requireText(value, label);
}
