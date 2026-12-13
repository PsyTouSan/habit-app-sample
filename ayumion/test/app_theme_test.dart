import 'package:ayumion/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('light and dark schemes stay off pure white and black', () {
    expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(AppTheme.light.colorScheme.surface, isNot(const Color(0xFFFFFFFF)));
    expect(AppTheme.dark.colorScheme.surface, isNot(const Color(0xFF000000)));
    expect(AppTheme.light.colorScheme.primary, const Color(0xFF1F7A72));
    expect(AppTheme.light.colorScheme.secondary, AppTheme.accent);
    expect(AppTheme.dark.colorScheme.secondary, const Color(0xFFF0C09A));
  });
}
