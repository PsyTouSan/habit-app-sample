import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  const List<(Locale, String, TextDirection)> languages =
      <(Locale, String, TextDirection)>[
        (Locale('en'), 'Main targets in progress', TextDirection.ltr),
        (Locale('ja'), '進行中のメインターゲット', TextDirection.ltr),
        (Locale('es'), 'Objetivos principales en curso', TextDirection.ltr),
        (Locale('pt'), 'Objetivos principais em andamento', TextDirection.ltr),
        (Locale('ar'), 'الأهداف الرئيسية الجارية', TextDirection.rtl),
      ];

  for (final (Locale locale, String title, TextDirection direction)
      in languages) {
    testWidgets('${locale.languageCode} shows its own home copy', (
      tester,
    ) async {
      await _expectHome(
        tester,
        locale: locale,
        title: title,
        direction: direction,
        languageCode: locale.languageCode,
      );
    });
  }

  for (final Locale device in const <Locale>[
    Locale('fr'),
    Locale('de', 'DE'),
    Locale('zh', 'CN'),
  ]) {
    testWidgets('${device.toLanguageTag()} shows English left to right', (
      tester,
    ) async {
      await _expectHome(
        tester,
        deviceLocales: <Locale>[device],
        title: 'Main targets in progress',
        direction: TextDirection.ltr,
        languageCode: 'en',
      );
      expect(find.text('الأهداف الرئيسية الجارية'), findsNothing);
    });
  }

  testWidgets('ja_JP keeps Japanese and stays left to right', (tester) async {
    await _expectHome(
      tester,
      deviceLocales: const <Locale>[Locale('ja', 'JP')],
      title: '進行中のメインターゲット',
      direction: TextDirection.ltr,
      languageCode: 'ja',
    );
  });

  testWidgets('pt_BR keeps Portuguese and stays left to right', (tester) async {
    await _expectHome(
      tester,
      deviceLocales: const <Locale>[Locale('pt', 'BR')],
      title: 'Objetivos principais em andamento',
      direction: TextDirection.ltr,
      languageCode: 'pt',
    );
  });

  testWidgets('ar_SA keeps Arabic and lays out right to left', (tester) async {
    await _expectHome(
      tester,
      deviceLocales: const <Locale>[Locale('ar', 'SA')],
      title: 'الأهداف الرئيسية الجارية',
      direction: TextDirection.rtl,
      languageCode: 'ar',
    );
  });
}

Future<void> _expectHome(
  WidgetTester tester, {
  Locale? locale,
  List<Locale>? deviceLocales,
  required String title,
  required TextDirection direction,
  required String languageCode,
}) async {
  if (deviceLocales != null) {
    tester.platformDispatcher.localesTestValue = deviceLocales;
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  }
  await pumpAyumion(tester, withTarget: true, locale: locale);
  expect(find.text(title), findsOneWidget);
  final BuildContext context = tester.element(
    find.byKey(const ValueKey<String>('home-page')),
  );
  expect(Directionality.of(context), direction);
  expect(Localizations.localeOf(context).languageCode, languageCode);
}
