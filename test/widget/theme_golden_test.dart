import 'dart:io';
import 'dart:math' as math;

import 'package:ascend/app.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

const _themes = {
  'light': AppearanceSettings(
    themeMode: AppThemeMode.light,
    dynamicColor: false,
  ),
  'dark': AppearanceSettings(
    themeMode: AppThemeMode.dark,
    pureBlack: false,
    dynamicColor: false,
  ),
  'oled': AppearanceSettings(themeMode: AppThemeMode.dark, dynamicColor: false),
  'mono_light': AppearanceSettings(
    themeMode: AppThemeMode.light,
    dynamicColor: false,
    seedColor: AppearanceSettings.monochromeSeed,
  ),
  'mono_dark': AppearanceSettings(
    themeMode: AppThemeMode.dark,
    dynamicColor: false,
    seedColor: AppearanceSettings.monochromeSeed,
  ),
};

double _contrast(Color a, Color b) {
  final (la, lb) = (a.computeLuminance(), b.computeLuminance());
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  setUpAll(() async {
    await initializeDateFormatting();
    // Real fonts, so the images are readable.
    final amiri = FontLoader('Amiri')
      ..addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
    await amiri.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    // Android's own font, from the copy that comes with the Flutter SDK.
    final sdk = Platform.environment['FLUTTER_ROOT']!;
    final roboto = FontLoader('Roboto');
    for (final weight in ['Light', 'Regular', 'Medium', 'Bold']) {
      final file = File(
        '$sdk/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf',
      );
      roboto.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
    await roboto.load();
  });

  for (final MapEntry(key: name, value: appearance) in _themes.entries) {
    testWidgets('home in the $name theme', (tester) async {
      tester.view
        ..physicalSize = const Size(412, 915)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          appearance: appearance,
        ),
      );
      await tester.pumpWidget(app.wrap(const AscendApp()));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      // The sky as sharp as on a phone.
      SkyAirRenderer.detail = 1.5;
      await tester.pump(const Duration(milliseconds: 40));
      await expectLater(
        find.byType(AscendApp),
        matchesGoldenFile('goldens/home_$name.png'),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('the fasting question fits one line on a narrow phone', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // A little larger, as some phone makers' fonts are wider than Roboto.
    tester.platformDispatcher.textScaleFactorTestValue = 1.08;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        fasting: FastingSettings(askOnHome: true, plan: FastingPlan(days: {})),
      ),
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    // The question is one line, beside the answers.
    final question = tester.getRect(find.text('Fasting today?'));
    final yes = tester.getRect(find.widgetWithText(FilledButton, 'Yes'));
    expect(question.height, lessThan(30));
    expect(question.center.dy, inInclusiveRange(yes.top, yes.bottom));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('fasting pill and calendar', (tester) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: AppSettings(
        onboarded: true,
        place: algiers,
        appearance: _themes['oled']!,
      ),
    );
    await app.services.fasting.save((
      day: CivilDate(2026, 3, 10),
      fasting: true,
    ));
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle();
    await expectLater(
      find.byType(AscendApp),
      matchesGoldenFile('goldens/fasting.png'),
    );
    await tester.tap(find.byIcon(Icons.calendar_month_outlined));
    await settle();
    await expectLater(
      find.byType(AscendApp),
      matchesGoldenFile('goldens/calendar.png'),
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('pure black is #000000 for surface and scaffold', () {
    final theme = AscendTheme.dark(_themes['oled']!);
    expect(theme.colorScheme.surface, const Color(0xFF000000));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF000000));
    final tones = [
      theme.colorScheme.surface,
      theme.colorScheme.surfaceContainerLow,
      theme.colorScheme.surfaceContainer,
      theme.colorScheme.surfaceContainerHigh,
      theme.colorScheme.surfaceContainerHighest,
    ].map((c) => c.computeLuminance()).toList();
    for (var i = 1; i < tones.length; i++) {
      expect(tones[i], greaterThan(tones[i - 1]));
    }
  });

  test('every page colour of the Quran meets WCAG AA', () {
    for (final settings in _themes.values) {
      final app = settings.themeMode == AppThemeMode.light
          ? AscendTheme.light(settings)
          : AscendTheme.dark(settings);
      for (final page in QuranPage.values) {
        final c = AscendTheme.page(app, settings, page).colorScheme;
        for (final (front, back) in [
          (c.onSurface, c.surface),
          (c.onSurface, c.surfaceContainer),
          (c.onSurfaceVariant, c.surface),
          (c.onSurfaceVariant, c.surfaceContainer),
          (c.primary, c.surface),
          (c.onPrimaryContainer, c.primaryContainer),
          (c.onTertiaryContainer, c.tertiaryContainer),
        ]) {
          expect(
            _contrast(front, back),
            greaterThanOrEqualTo(4.5),
            reason: page.name,
          );
        }
      }
    }
  });

  test('text meets WCAG AA in every theme and accent', () {
    const seeds = [
      AppearanceSettings.defaultSeed,
      0xFF1F5FA8,
      0xFF7A4B9E,
      0xFFA63D57,
      0xFFB3681E,
      0xFF5B6B2F,
      0xFF5C6470,
    ];
    for (final MapEntry(key: name, value: base) in _themes.entries) {
      for (final seed in seeds) {
        final settings = base.copyWith(seedColor: seed);
        final theme = base.themeMode == AppThemeMode.light
            ? AscendTheme.light(settings)
            : AscendTheme.dark(settings);
        final c = theme.colorScheme;
        final pairs = {
          'text': (c.onSurface, c.surface),
          'text on highest container': (c.onSurface, c.surfaceContainerHighest),
          'secondary': (c.onSurfaceVariant, c.surface),
          'secondary on container': (c.onSurfaceVariant, c.surfaceContainer),
          'accent': (c.primary, c.surface),
          'on accent': (c.onPrimary, c.primary),
          'on accent container': (c.onPrimaryContainer, c.primaryContainer),
          'text on accent container': (c.onSurface, c.primaryContainer),
          'secondary on highest': (
            c.onSurfaceVariant,
            c.surfaceContainerHighest,
          ),
          'error': (c.error, c.surface),
        };
        for (final MapEntry(key: role, value: (front, back)) in pairs.entries) {
          expect(
            _contrast(front, back),
            greaterThanOrEqualTo(4.5),
            reason: '$role, $name, ${seed.toRadixString(16)}',
          );
        }
        // Disabled text is exempt from AA, but must still be readable.
        expect(
          _contrast(
            Color.alphaBlend(theme.disabledColor, c.surface),
            c.surface,
          ),
          greaterThanOrEqualTo(3),
        );
      }
    }
  });
}
