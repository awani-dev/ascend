import 'package:ascend/app.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/accent_wheel.dart';
import 'package:ascend/features/settings/presentation/hue_ring.dart';
import 'package:ascend/l10n/gen/app_localizations_en.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

void main() {
  setUpAll(initializeDateFormatting);

  group('the wheel', () {
    double apart(Color a, Color b) =>
        (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs();

    test('shows the very accents that the app makes of it', () {
      for (final seed in AccentWheel.seeds) {
        final accent = AscendTheme.accent(seed, Brightness.light).primary;
        expect(apart(accent, Color(seed)), lessThan(0.05), reason: '$seed');
      }
    });

    test('goes round in small steps, all dark enough for a white mark', () {
      const seeds = AccentWheel.seeds;
      for (var i = 0; i < seeds.length; i++) {
        final color = Color(seeds[i]);
        expect(
          apart(color, Color(seeds[i - 1 < 0 ? 71 : i - 1])),
          lessThan(0.1),
        );
        expect(1.05 / (color.computeLuminance() + 0.05), greaterThan(4.5));
      }
    });

    test('names the ready accents as they are named', () {
      final l10n = AppLocalizationsEn();
      for (final (seed, name) in [
        (AppearanceSettings.defaultSeed, l10n.colorTeal),
        (0xFF1F5FA8, l10n.colorBlue),
        (0xFF2E7D32, l10n.colorGreen),
        (0xFF7A4B9E, l10n.colorPurple),
        (0xFFB3261E, l10n.colorRed),
        (0xFFC2407F, l10n.colorPink),
        (0xFFB85800, l10n.colorOrange),
        (0xFF5B6B2F, l10n.colorOlive),
      ]) {
        expect(AccentWheel.nameOf(AccentWheel.nearest(seed), l10n), name);
      }
    });
  });

  group('on the page', () {
    late ProviderContainer container;
    Future<void> open(WidgetTester tester, AppearanceSettings look) async {
      tester.useWindow(const Size(599, 1600));
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          appearance: look,
        ),
      );
      await tester.pumpWidget(app.wrap(const AscendApp()));
      await tester.pump();
      final scaffold = tester.element(find.byType(Scaffold).first);
      container = ProviderScope.containerOf(scaffold);
      GoRouter.of(scaffold).go('/section/appearance');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    AppearanceSettings look() => container.read(settingsProvider).appearance;
    Finder dot(String name) => find.bySemanticsLabel(name);
    Future<void> tap(WidgetTester tester, Finder finder) async {
      await tester.tap(finder);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('any colour can be picked, and is marked then', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, const AppearanceSettings());
      expect(tester.getSemantics(dot('Teal')), isSemantics(isSelected: true));
      await tap(tester, dot('Your own color'));
      // Around to the top, and one step back.
      Offset on(int position) =>
          tester.getCenter(find.byType(HueRing)) +
          Offset.fromDirection(HueRing.angleOf(position), HueRing.radius);
      final finger = await tester.startGesture(on(30));
      for (final position in [20, 10, 0, 71]) {
        await finger.moveTo(on(position));
      }
      await finger.up();
      await tester.pump();
      expect(
        look().seedColor,
        AppearanceSettings.defaultSeed,
        reason: 'nothing changes before it is saved',
      );
      await tap(tester, find.text('Save'));
      expect(look().seedColor, AccentWheel.seeds.last);
      expect(look().dynamicColor, isFalse);
      expect(
        tester.getSemantics(dot('Your own color')),
        isSemantics(isSelected: true),
      );
      expect(tester.getSemantics(dot('Teal')), isSemantics(isSelected: false));

      await tap(tester, dot('Blue').first);
      expect(look().seedColor, 0xFF1F5FA8);
      semantics.dispose();
    });

    testWidgets('a colour that was not moved stays what it is', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, const AppearanceSettings(seedColor: 0xFF5C6470));
      await tap(tester, dot('Your own color'));
      await tap(tester, find.text('Save'));
      expect(look().seedColor, 0xFF5C6470);
      semantics.dispose();
    });

    testWidgets('black and white opens at a colour that can be seen', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(
        tester,
        const AppearanceSettings(seedColor: AppearanceSettings.monochromeSeed),
      );
      await tap(tester, dot('Your own color'));
      await tap(tester, find.text('Save'));
      expect(AccentWheel.seeds, contains(look().seedColor));
      semantics.dispose();
    });
  });
}
