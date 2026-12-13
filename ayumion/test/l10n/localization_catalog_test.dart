import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ja, ar, es, and pt define every English message', () {
    final Map<String, Object?> english = _readArb('app_en.arb');
    final List<String> template = <String>[
      for (final String key in english.keys)
        if (!key.startsWith('@')) key,
    ];
    final StringBuffer gaps = StringBuffer();
    for (final String language in const <String>['ja', 'ar', 'es', 'pt']) {
      final Map<String, Object?> localized = _readArb('app_$language.arb');
      final List<String> missing = <String>[
        for (final String key in template)
          if (!localized.containsKey(key)) key,
      ];
      if (missing.isNotEmpty) {
        gaps.writeln('$language (${missing.length}): ${missing.join(', ')}');
      }
    }
    expect(gaps.toString(), isEmpty);
  });
}

Map<String, Object?> _readArb(String name) {
  final File file = File('lib/l10n/$name');
  expect(file.existsSync(), isTrue, reason: file.path);
  final Object? decoded = jsonDecode(file.readAsStringSync());
  return Map<String, Object?>.from(decoded! as Map);
}
