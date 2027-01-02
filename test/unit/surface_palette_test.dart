import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/platform/surface_palette.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/contrast.dart';

void main() {
  SurfacePalette palette(
    HomeWidgetTheme theme,
    Brightness phone, [
    AppearanceSettings appearance = const AppearanceSettings(),
  ]) => SurfacePalette.of(theme, appearance, phone: phone);

  test('only the theme "same as phone" follows light and dark mode', () {
    for (final theme in HomeWidgetTheme.values) {
      final light = palette(theme, Brightness.light).background;
      final dark = palette(theme, Brightness.dark).background;
      expect(
        light == dark,
        theme != HomeWidgetTheme.system,
        reason: '${theme.name}: $light and $dark',
      );
    }
  });

  test('every colour of a widget is easy to read on its background', () {
    for (final theme in HomeWidgetTheme.values) {
      for (final phone in Brightness.values) {
        for (final seed in const [
          AppearanceSettings.defaultSeed,
          AppearanceSettings.monochromeSeed,
          0xFF1F5FA8,
          0xFF7A4B9E,
          0xFFA63D57,
          0xFFB3681E,
          0xFF5B6B2F,
          0xFF5C6470,
        ]) {
          final colors = palette(
            theme,
            phone,
            AppearanceSettings(seedColor: seed, dynamicColor: false),
          );
          for (final (name, front, back) in [
            ('text', colors.text, colors.background),
            ('muted', colors.muted, colors.background),
            ('accent', colors.accent, colors.background),
            ('next prayer', colors.onAccent, colors.accent),
            ('container', colors.onContainer, colors.container),
          ]) {
            expect(
              contrast(front, back),
              greaterThanOrEqualTo(4.5),
              reason: '$name, ${theme.name}, ${phone.name}, $seed',
            );
          }
        }
      }
    }
  });
}
