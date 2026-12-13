import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Apple projects develop in English and know every supported language',
    () {
      for (final String project in const <String>[
        'ios/Runner.xcodeproj/project.pbxproj',
        'macos/Runner.xcodeproj/project.pbxproj',
      ]) {
        final String source = File(project).readAsStringSync();
        expect(source, contains('developmentRegion = en;'), reason: project);
        final RegExp regions = RegExp(
          r'knownRegions = \((.*?)\);',
          dotAll: true,
        );
        final String? body = regions.firstMatch(source)?.group(1);
        expect(body, isNotNull, reason: project);
        for (final String language in const <String>[
          'en',
          'Base',
          'ja',
          'ar',
          'es',
          'pt',
        ]) {
          expect(
            body,
            contains(language),
            reason: '$project is missing $language',
          );
        }
      }
    },
  );

  test(
    'Apple bundles declare English, Japanese, Arabic, Spanish, and Portuguese',
    () {
      for (final String plist in const <String>[
        'ios/Runner/Info.plist',
        'macos/Runner/Info.plist',
      ]) {
        final String source = File(plist).readAsStringSync();
        final RegExp block = RegExp(
          r'<key>CFBundleLocalizations</key>\s*<array>(.*?)</array>',
          dotAll: true,
        );
        final String? body = block.firstMatch(source)?.group(1);
        expect(body, isNotNull, reason: '$plist has no CFBundleLocalizations');
        for (final String language in const <String>[
          'en',
          'ja',
          'ar',
          'es',
          'pt',
        ]) {
          expect(
            body,
            contains('<string>$language</string>'),
            reason: '$plist is missing $language',
          );
        }
      }
    },
  );
}
