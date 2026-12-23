import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Text in [font]. [size] and [height] are those of Amiri; other fonts are
/// adjusted to look the same size on the same lines.
TextStyle fontStyle(
  AppFont font,
  double size, {
  double? height,
  Color? color,
}) => TextStyle(
  fontFamily: font.family,
  // The default stands in for anything a font lacks.
  fontFamilyFallback: const ['Amiri'],
  fontSize: size * font.scale,
  height: height == null ? null : height / font.scale,
  color: color,
);

extension ReadingFonts on WidgetRef {
  /// For [text], in the Arabic font the user picked.
  TextStyle arabicStyle(
    String text,
    double size, {
    double? height,
    Color? color,
  }) => fontStyle(
    watch(settingsProvider.select((s) => s.appearance.arabicFont))
        .forText(text),
    size,
    height: height,
    color: color,
  );

  /// Quran text in the font the user picked.
  TextStyle quranStyle(double size, {double? height, Color? color}) =>
      fontStyle(
        watch(settingsProvider.select((s) => s.quran.font)),
        size,
        height: height,
        color: color,
      );

  /// The user's thickness for progress rings and bars, 1 being normal.
  double get progressThickness => watch(
    settingsProvider.select((s) => s.appearance.progressThickness / 100),
  );
}
