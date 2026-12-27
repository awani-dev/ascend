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

  /// For the translation of the Quran. It replaces the font of the app, instead
  /// of adding to it, because that may lack some of the letters.
  TextStyle translationStyle(double size, {Color? color}) => fontStyle(
    watch(settingsProvider.select((s) => s.appearance.interfaceFont))
        .forTranslation,
    size,
    height: 1.5,
    color: color,
  ).copyWith(inherit: false);

  /// The user's thickness for progress rings and bars, 1 being normal.
  double get progressThickness => watch(
    settingsProvider.select((s) => s.appearance.progressThickness / 100),
  );
}
