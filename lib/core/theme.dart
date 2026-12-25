import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart' show QuranPage;
import 'package:ascend/features/settings/domain/app_settings.dart';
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

  /// The colours of the page the Quran is read on.
  static ThemeData page(
    ThemeData app,
    AppearanceSettings settings,
    QuranPage page,
  ) {
    const brown = Color(0xFF8A5A1B);
    return switch (page) {
      QuranPage.app => app,
      QuranPage.sepia => _build(
        ColorScheme.fromSeed(seedColor: brown).copyWith(
          surface: const Color(0xFFF7EFDF),
          surfaceContainerLow: const Color(0xFFF3E9D5),
          surfaceContainer: const Color(0xFFF0E5CE),
          surfaceContainerHigh: const Color(0xFFEADDC2),
          surfaceContainerHighest: const Color(0xFFE3D4B5),
          onSurface: const Color(0xFF2B2117),
          onSurfaceVariant: const Color(0xFF5A4B38),
          outlineVariant: const Color(0xFFD5C4A3),
        ),
        settings,
      ),
      QuranPage.night => _build(
        ColorScheme.fromSeed(
          seedColor: brown,
          brightness: Brightness.dark,
        ).copyWith(
          surface: const Color(0xFF1A1611),
          surfaceContainerLow: const Color(0xFF201B15),
          surfaceContainer: const Color(0xFF26201A),
          surfaceContainerHigh: const Color(0xFF2F2820),
          surfaceContainerHighest: const Color(0xFF3A3128),
          onSurface: const Color(0xFFE6D9C3),
          onSurfaceVariant: const Color(0xFFBFAF96),
          outlineVariant: const Color(0xFF463B2F),
        ),
        settings,
      ),
    };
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

  static const _button = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size.square(48)),
  );

  static ThemeData _build(
    ColorScheme scheme,
    AppearanceSettings settings, [
    AppLanguage language = AppLanguage.english,
  ]) {
    final isDark = scheme.brightness == Brightness.dark;
    final base = ThemeData(
      colorScheme: scheme,
      fontFamily: settings.interfaceFont.forLanguage(language.code).family,
    );
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      // Disabled text must stay readable on pure black.
      disabledColor: scheme.onSurface.withValues(alpha: 0.55),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        titleTextStyle: _titleFont(
          base.textTheme.headlineMedium,
          language,
        )?.copyWith(fontSize: 28, color: scheme.onSurface),
        systemOverlayStyle:
            (isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                .copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainer,
        shape: const RoundedRectangleBorder(borderRadius: Corners.card),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        elevation: 0,
      ),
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
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      listTileTheme: const ListTileThemeData(minTileHeight: 56),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      // As high as they are to the touch.
      filledButtonTheme: const FilledButtonThemeData(style: _button),
      outlinedButtonTheme: const OutlinedButtonThemeData(style: _button),
      textButtonTheme: const TextButtonThemeData(style: _button),
    );
  }
}

/// The app's own voice for names in Arabic and Latin letters, which Amiri
/// draws alike.
TextStyle? displayFont(TextStyle? base) => base?.copyWith(
  fontFamily: 'Amiri',
  fontWeight: FontWeight.w700,
  letterSpacing: 0,
  height: 1.35,
);

extension TitleFont on BuildContext {
  /// For titles in the language of the app.
  TextStyle? titleFont(TextStyle? base) => _titleFont(
    base,
    AppLanguage.fromCode(Localizations.localeOf(this).languageCode),
  );
}

/// Amiri where it has the letters. Elsewhere the font of the app, which looks
/// larger at the same size, so that a title never mixes two fonts.
TextStyle? _titleFont(TextStyle? base, AppLanguage language) =>
    language.hasTitleFont
    ? displayFont(base)
    : base?.copyWith(
        fontSize: base.fontSize == null ? null : base.fontSize! * 0.88,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
        height: 1.35,
      );

/// Tabular figures stop a ticking countdown from shifting sideways.
const tabularFigures = [FontFeature.tabularFigures()];
