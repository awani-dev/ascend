import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_wheel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/contrast.dart';

void main() {
  test('icons stand out from what is behind them, with every accent', () {
    for (final seed in [
      AppearanceSettings.monochromeSeed,
      ...AccentWheel.seeds,
    ]) {
      final settings = AppearanceSettings(dynamicColor: false, seedColor: seed);
      for (final theme in [
        AscendTheme.light(settings),
        AscendTheme.dark(settings),
      ]) {
        final colors = theme.colorScheme;
        for (final (ink, ground) in [
          // Badges, and the one of the next prayer.
          (colors.onSecondaryContainer, colors.secondaryContainer),
          (colors.onPrimary, colors.primary),
          // Bells, also in the row of the next prayer, and the ring.
          (colors.primary, colors.surfaceContainer),
          (colors.primary, colors.primaryContainer),
        ]) {
          expect(
            contrast(ink, ground),
            greaterThanOrEqualTo(3),
            reason: '$seed ${colors.brightness}',
          );
        }
      }
    }
  });
}
