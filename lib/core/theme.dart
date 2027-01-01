import 'dart:math' as math;

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Builds light, dark and OLED themes from one colour scheme.
abstract final class AscendTheme {
  static ThemeData light(
    AppearanceSettings settings, {
    ColorScheme? dynamic,
    AppLanguage language = AppLanguage.english,
  }) =>
      _build(_scheme(settings, dynamic, Brightness.light), settings, language);

  static ThemeData dark(
    AppearanceSettings settings, {
    ColorScheme? dynamic,
    AppLanguage language = AppLanguage.english,
  }) {
    final scheme = _scheme(settings, dynamic, Brightness.dark);
    return _build(
      settings.pureBlack ? _oled(scheme) : scheme,
      settings,
      language,
    );
  }

  static ColorScheme _scheme(
    AppearanceSettings settings,
    ColorScheme? dynamic,
    Brightness brightness,
  ) => settings.dynamicColor && dynamic != null
      // Only the wallpaper's primary is used: platform schemes can lack the
      // newer surface container roles.
      ? ColorScheme.fromSeed(seedColor: dynamic.primary, brightness: brightness)
      : accent(settings.seedColor, brightness);

  /// The colours that go with an accent the user picked.
  static ColorScheme accent(int seed, Brightness brightness) =>
      seed == AppearanceSettings.monochromeSeed
      ? _monochrome(brightness)
      : ColorScheme.fromSeed(seedColor: Color(seed), brightness: brightness);

  /// Black or white, whichever is easier to read on [paper].
  static Color inkOn(Color paper) =>
      contrast(Colors.white, paper) > contrast(Colors.black, paper)
      ? Colors.white
      : Colors.black;

  /// [color], as far towards black or white as it takes to read it on [paper].
  static Color readable(Color color, Color paper) {
    final ink = inkOn(paper);
    var shade = color;
    for (var i = 1; i <= 10 && contrast(shade, paper) < 4.5; i++) {
      shade = Color.lerp(color, ink, i / 10)!;
    }
    return shade;
  }

  /// From 1 to 21. Text needs 4.5.
  static double contrast(Color a, Color b) {
    final (first, second) = (a.computeLuminance(), b.computeLuminance());
    return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
  }

  static ColorScheme _monochrome(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF808080),
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
    );
    // The variant pairs its strongest container with a mid grey. A softer one
    // keeps every text colour readable on it.
    return brightness == Brightness.light
        ? scheme.copyWith(
            primaryContainer: const Color(0xFFDADADA),
            onPrimaryContainer: const Color(0xFF111111),
          )
        : scheme.copyWith(
            primaryContainer: const Color(0xFF3A3A3A),
            onPrimaryContainer: const Color(0xFFFFFFFF),
          );
  }

  /// True black background, with containers just far enough apart to see.
  static ColorScheme _oled(ColorScheme scheme) => scheme.copyWith(
    surface: const Color(0xFF000000),
    surfaceDim: const Color(0xFF000000),
    surfaceContainerLowest: const Color(0xFF000000),
    surfaceContainerLow: const Color(0xFF0B0D0C),
    surfaceContainer: const Color(0xFF121514),
    surfaceContainerHigh: const Color(0xFF1A1E1C),
    surfaceContainerHighest: const Color(0xFF232826),
    surfaceBright: const Color(0xFF2E3431),
    onSurface: const Color(0xFFF1F4F2),
    onSurfaceVariant: const Color(0xFFBEC7C3),
    outline: const Color(0xFF87908C),
    outlineVariant: const Color(0xFF363D3A),
  );

  /// Buttons of Material 3 Expressive, whose corners change under the finger.
  static const _expressive = StyleVariant.material3Expressive;

  static const _button = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(48)),
  );

  static ThemeData _build(
    ColorScheme scheme,
    AppearanceSettings settings, [
    AppLanguage language = AppLanguage.english,
  ]) {
    final isDark = scheme.brightness == Brightness.dark;
    final fonts = [?settings.font, ...appFonts(language)];
    final base = ThemeData(
      colorScheme: scheme,
      typography: Typography.material2025(
        platform: defaultTargetPlatform,
        colorScheme: scheme,
      ),
      fontFamily: fonts.first,
      fontFamilyFallback: fonts.sublist(1),
    );
    // Cards are lighter than the page, except on a page that is pure black.
    final isBlack = isDark && settings.pureBlack;
    final page = isBlack ? scheme.surface : scheme.surfaceContainer;
    final card = isBlack ? scheme.surfaceContainer : scheme.surface;
    return base.copyWith(
      scaffoldBackgroundColor: page,
      canvasColor: page,
      // Disabled text must stay readable on pure black.
      disabledColor: scheme.onSurface.withValues(alpha: 0.55),
      appBarTheme: AppBarTheme(
        backgroundColor: page,
        scrolledUnderElevation: 0,
        // The sizes of the text theme are not known here yet.
        titleTextStyle: titleStyle(base.textTheme.headlineMedium)?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w500,
          color: scheme.onSurface,
        ),
        systemOverlayStyle:
            (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                ),
      ),
      // By default a page opens as a still picture, and what is read from the
      // phone would only appear when it ends.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          ...const PageTransitionsTheme().builders,
          TargetPlatform.android: const PredictiveBackPageTransitionsBuilder(
            allowSnapshotting: false,
          ),
        },
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: card,
        shape: const RoundedRectangleBorder(borderRadius: Corners.card),
      ),
      // The newest look of Material, which is not yet the default of these. The
      // switch for it goes away once it is.
      // ignore: deprecated_member_use
      sliderTheme: const SliderThemeData(year2023: false),
      // As above.
      // ignore: deprecated_member_use
      progressIndicatorTheme: const ProgressIndicatorThemeData(year2023: false),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        showDragHandle: true,
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
      ),
      inputDecorationTheme: const InputDecorationThemeData(
        border: OutlineInputBorder(borderRadius: Corners.field),
      ),
      navigationRailTheme: NavigationRailThemeData(backgroundColor: page),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      listTileTheme: const ListTileThemeData(minTileHeight: 56),
      snackBarTheme: const SnackBarThemeData(
        // A button goes below the message only if it needs half of the width.
        actionOverflowThreshold: 0.5,
        behavior: SnackBarBehavior.floating,
      ),
      // As high as they are to the touch.
      filledButtonTheme: const FilledButtonThemeData(
        style: _button,
        variant: _expressive,
      ),
      outlinedButtonTheme: const OutlinedButtonThemeData(
        style: _button,
        variant: _expressive,
      ),
      textButtonTheme: const TextButtonThemeData(
        style: _button,
        variant: _expressive,
      ),
      iconButtonTheme: const IconButtonThemeData(variant: _expressive),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        variant: _expressive,
      ),
      // On or off is not told by colour and place alone.
      switchTheme: const SwitchThemeData(
        thumbIcon: WidgetStateProperty.fromMap({
          WidgetState.selected: Icon(Icons.check_outlined),
        }),
      ),
    );
  }
}

/// For titles and names: the emphasized styles of Material 3 Expressive, which
/// are medium when large and bold when small.
TextStyle? titleStyle(TextStyle? base) => base?.copyWith(
  fontWeight: (base.fontSize ?? 0) >= 22 ? FontWeight.w500 : FontWeight.w700,
  letterSpacing: 0,
);

/// Tabular figures stop a ticking countdown from shifting sideways.
const tabularFigures = [FontFeature.tabularFigures()];
