import 'package:ayumion/app/locale_resolution.dart';
import 'package:ayumion/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const List<Locale> supported = AppLocalizations.supportedLocales;

  test(
    'supported languages are Arabic, English, Spanish, Japanese, and Portuguese',
    () {
      expect(
        supported.map((Locale locale) => locale.languageCode).toList(),
        <String>['ar', 'en', 'es', 'ja', 'pt'],
      );
      expect(
        AppLocalizations.delegate.isSupported(const Locale('en', 'US')),
        isTrue,
      );
      expect(
        AppLocalizations.delegate.isSupported(const Locale('fr')),
        isFalse,
      );
      expect(
        AppLocalizations.delegate.isSupported(const Locale('zh')),
        isFalse,
      );
    },
  );

  test('a supported device language is kept, including region variants', () {
    expect(
      resolveAppLocale(const <Locale>[Locale('ja', 'JP')], supported),
      const Locale('ja'),
    );
    expect(
      resolveAppLocale(const <Locale>[Locale('pt', 'BR')], supported),
      const Locale('pt'),
    );
    expect(
      resolveAppLocale(const <Locale>[Locale('ar', 'EG')], supported),
      const Locale('ar'),
    );
    expect(
      resolveAppLocale(const <Locale>[Locale('es', 'MX')], supported),
      const Locale('es'),
    );
    expect(
      resolveAppLocale(const <Locale>[Locale('en', 'GB')], supported),
      const Locale('en'),
    );
  });

  test('an unsupported device language resolves to English', () {
    expect(
      resolveAppLocale(const <Locale>[Locale('fr')], supported),
      const Locale('en'),
    );
    expect(
      resolveAppLocale(const <Locale>[Locale('de', 'DE')], supported),
      const Locale('en'),
    );
    expect(
      resolveAppLocale(const <Locale>[Locale('zh', 'CN')], supported),
      const Locale('en'),
    );
    expect(
      resolveAppLocale(const <Locale>[Locale('fr'), Locale('ja')], supported),
      const Locale('ja'),
    );
    expect(resolveAppLocale(const <Locale>[], supported), const Locale('en'));
    expect(resolveAppLocale(null, supported), const Locale('en'));
  });
}
