import 'package:flutter/widgets.dart';

/// Chooses a supported locale. An unsupported device language stays English.
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  final List<Locale> available = List<Locale>.of(supported);
  final Locale english = _matchLanguage(available, 'en') ?? const Locale('en');
  if (preferred == null) {
    return english;
  }
  for (final Locale requested in preferred) {
    final Locale? match = _matchLanguage(available, requested.languageCode);
    if (match != null) {
      return match;
    }
  }
  return english;
}

Locale? _matchLanguage(List<Locale> available, String languageCode) {
  for (final Locale locale in available) {
    if (locale.languageCode == languageCode) {
      return locale;
    }
  }
  return null;
}
