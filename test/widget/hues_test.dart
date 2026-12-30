import 'package:ascend/core/hues.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_wheel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/contrast.dart';

void main() {
  testWidgets('coloured icons stand out from what is behind them', (
    tester,
  ) async {
    for (final settings in [
      const AppearanceSettings(dynamicColor: false),
      const AppearanceSettings(
        dynamicColor: false,
        seedColor: AppearanceSettings.monochromeSeed,
      ),
      for (final seed in AccentWheel.seeds)
        AppearanceSettings(dynamicColor: false, seedColor: seed),
    ]) {
      for (final theme in [
        AscendTheme.light(settings),
        AscendTheme.dark(settings),
      ]) {
        await tester.pumpWidget(
          Theme(data: theme, child: const SizedBox.expand()),
        );
        final context = tester.element(find.byType(SizedBox));
        final colors = theme.colorScheme;
        for (final hue in Hue.values) {
          final (:ink, :ground) = hue.of(context);
          for (final behind in [
            ground,
            colors.surface,
            colors.surfaceContainerLow,
            colors.surfaceContainer,
            colors.primaryContainer,
          ]) {
            expect(
              contrast(ink, behind),
              greaterThanOrEqualTo(3),
              reason: '${settings.seedColor} ${colors.brightness} $hue $behind',
            );
          }
        }
      }
    }
  });
}
