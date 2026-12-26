import 'dart:math' as math;

import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The colours all around the wheel, as the app shows them.
///
/// A theme takes only the hue of its accent, and chooses by itself how strong
/// and how light it is. So a hue is all there is to pick, and the slider shows
/// just the colours that come out of it.
abstract final class AccentWheel {
  /// The accents of light mode, in even steps from red to pink. All are dark
  /// enough for a white mark on them, like the ready ones.
  static const seeds = [
    0xFF8E4955, 0xFF8F4A4F, 0xFF904A49, 0xFF904A43, 0xFF904B3D, 0xFF8F4C37, //
    0xFF8E4D30, 0xFF8D4E2B, 0xFF8C4F26, 0xFF8A5021, 0xFF87521C, 0xFF855318, //
    0xFF825513, 0xFF7F5610, 0xFF7C580D, 0xFF78590C, 0xFF745B0C, 0xFF705D0D, //
    0xFF6C5E0F, 0xFF676013, 0xFF626117, 0xFF5E621B, 0xFF586420, 0xFF536525, //
    0xFF4E662A, 0xFF48672F, 0xFF426834, 0xFF3C6939, 0xFF36693E, 0xFF306A43, //
    0xFF296A48, 0xFF216A4D, 0xFF1B6B51, 0xFF126B56, 0xFF076B5B, 0xFF006A60, //
    0xFF006A64, 0xFF006A68, 0xFF00696C, 0xFF006970, 0xFF006874, 0xFF006878, //
    0xFF00677C, 0xFF0A6780, 0xFF146683, 0xFF1D6586, 0xFF236488, 0xFF2B638B, //
    0xFF31628D, 0xFF36618E, 0xFF3E5F90, 0xFF435E91, 0xFF485D92, 0xFF4D5C92, //
    0xFF535A92, 0xFF585992, 0xFF5C5891, 0xFF615690, 0xFF66558E, 0xFF6A548D, //
    0xFF6E528A, 0xFF725188, 0xFF765085, 0xFF794F81, 0xFF7D4E7D, 0xFF804D79, //
    0xFF834C75, 0xFF854B70, 0xFF884B6B, 0xFF8A4A66, 0xFF8C4A60, 0xFF8D4A5A, //
  ];

  static final List<Color> _light = [for (final seed in seeds) Color(seed)];

  /// Every third is enough to blend the others, and it has to be worked out.
  static final List<Color> _dark = [
    for (var i = 0; i < seeds.length; i += 3) _onDark(seeds[i]),
    _onDark(seeds.last),
  ];

  static Color _onDark(int seed) =>
      AscendTheme.accent(seed, Brightness.dark).primary;

  static List<Color> shown(Brightness brightness) =>
      brightness == Brightness.light ? _light : _dark;

  /// Where on the wheel [seed] is, or what comes closest to it.
  static int nearest(int seed) {
    final wanted = Color(
      seed == AppearanceSettings.monochromeSeed
          ? AppearanceSettings.defaultSeed
          : seed,
    );
    double distance(int other) {
      final color = Color(other);
      return math.pow(color.r - wanted.r, 2) +
          math.pow(color.g - wanted.g, 2) +
          math.pow(color.b - wanted.b, 2).toDouble();
    }

    var best = 0;
    for (var i = 1; i < seeds.length; i++) {
      if (distance(seeds[i]) < distance(seeds[best])) best = i;
    }
    return best;
  }

  static String nameOf(int position, AppLocalizations l10n) =>
      switch (position) {
        < 7 => l10n.colorRed,
        < 14 => l10n.colorOrange,
        < 24 => l10n.colorOlive,
        < 33 => l10n.colorGreen,
        < 43 => l10n.colorTeal,
        < 57 => l10n.colorBlue,
        < 65 => l10n.colorPurple,
        _ => l10n.colorPink,
      };
}
