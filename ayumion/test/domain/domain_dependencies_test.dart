import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('domain and use cases do not import Flutter, Riverpod, or Drift', () {
    final Iterable<File> files =
        <Directory>[
              Directory('lib/shared/domain'),
              Directory('lib/features/user/domain'),
              Directory('lib/features/user/application'),
              Directory('lib/features/main_target/domain'),
              Directory('lib/features/main_target/application'),
              Directory('lib/features/scheduled_session/domain'),
              Directory('lib/features/scheduled_session/application'),
            ]
            .expand(
              (Directory directory) => directory.listSync(recursive: true),
            )
            .whereType<File>()
            .where((File file) {
              final String path = file.path.replaceAll('\\', '/');
              return path.endsWith('.dart') &&
                  !path.endsWith('.freezed.dart') &&
                  !path.endsWith('.g.dart');
            });

    const List<String> forbidden = <String>[
      'package:flutter/',
      'package:flutter_test/',
      'package:hooks_riverpod/',
      'package:flutter_riverpod/',
      'package:riverpod/',
      'package:flutter_hooks/',
      'package:drift/',
      'package:drift_flutter/',
      'package:sqlite3/',
      'dart:ui',
    ];

    expect(files, isNotEmpty);
    for (final File file in files) {
      final String source = file.readAsStringSync();
      for (final String pattern in forbidden) {
        expect(
          source.contains(pattern),
          isFalse,
          reason: '${file.path} imports $pattern',
        );
      }
    }
  });
}
