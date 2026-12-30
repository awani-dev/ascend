import 'package:ascend/core/page_layout.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// Pages with nothing to show, and pages with little or much room.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final figtree = FontLoader('Figtree')
      ..addFont(rootBundle.load('assets/fonts/Figtree-Variable.ttf'));
    await figtree.load();
  });

  Future<void> open(
    WidgetTester tester,
    String path, {
    Size size = const Size(412, 915),
    double scale = 1,
    int hour = 13,
    AppSettings settings = const AppSettings(onboarded: true, place: algiers),
  }) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, hour),
      settings: settings,
    );
    await tester.start(app, size: size, textScale: scale);
    if (settings.onboarded) await tester.go(path);
  }

  testWidgets('a page that needs a place leads to where it is chosen', (
    tester,
  ) async {
    for (final path in ['/day', '/month', '/qibla']) {
      await open(tester, path, settings: const AppSettings(onboarded: true));
      await tester.tap(find.text('Choose location'));
      await tester.settle();
      expect(find.byType(LocationScreen), findsOneWidget, reason: path);
      await tester.leave();
    }
  });

  testWidgets('the setup says why it cannot go on', (tester) async {
    await open(tester, '/', settings: const AppSettings());
    await tester.tap(find.text('Continue'));
    await tester.settle();
    const missing = 'Choose your location to see prayer times.';
    expect(find.text(missing), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'alg');
    await tester.settle();
    await tester.tap(find.text('Algiers'));
    await tester.settle();
    expect(find.text(missing), findsNothing);
    expect(find.text('Algiers time'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('a long title goes on in a second line', (tester) async {
    double height() => tester
        .getSize(
          find.descendant(
            of: find.byType(PageTitleBar),
            matching: find.text('Make sure alarms ring'),
          ),
        )
        .height;
    // A font of the app, as the one of the tests is far wider than real ones.
    const settings = AppSettings(
      onboarded: true,
      place: algiers,
      appearance: AppearanceSettings(interfaceFont: InterfaceFont.figtree),
    );
    const size = Size(320, 640);
    await open(tester, '/reliability', settings: settings, size: size);
    final single = height();
    await tester.leave();
    await open(
      tester,
      '/reliability',
      settings: settings,
      size: size,
      scale: 2,
    );
    expect(height(), greaterThan(single * 2));
    expect(tester.takeException(), isNull);
    await tester.leave();
  });

  testWidgets('the fullest home is in view on a common phone', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 37);
    // A fast and athkar that are due at the same time.
    await open(
      tester,
      '/',
      size: const Size(376, 830),
      hour: 17,
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        appearance: AppearanceSettings(interfaceFont: InterfaceFont.figtree),
        fasting: FastingSettings(
          plan: FastingPlan(weekdays: {DateTime.tuesday}),
        ),
      ),
    );
    expect(find.text('Iftar in 1 h 10 min'), findsOneWidget);
    final last = find.ancestor(
      of: find.text('Evening athkar'),
      matching: find.byType(Card),
    );
    expect(
      tester.getRect(last).bottom,
      lessThan(tester.getRect(find.byType(NavigationBar)).top),
    );
    await tester.leave();
  });

  testWidgets('cards of home are equally high, and large text gets room', (
    tester,
  ) async {
    Size card(String text) => tester.getSize(
      find
          .ancestor(of: find.textContaining(text), matching: find.byType(Card))
          .first,
    );
    const settings = AppSettings(
      onboarded: true,
      place: algiers,
      appearance: AppearanceSettings(interfaceFont: InterfaceFont.figtree),
      fasting: FastingSettings(plan: FastingPlan(weekdays: {DateTime.tuesday})),
    );
    const size = Size(376, 830);
    await open(tester, '/', size: size, settings: settings);
    for (final text in [
      ...['Quran', 'Memorize', 'After-prayer athkar'],
    ]) {
      expect(card(text).height, card('Iftar in').height, reason: text);
    }
    expect(card('Iftar in').height, greaterThanOrEqualTo(56));
    expect(card('Quran').width, card('Memorize').width);
    await tester.leave();
    await open(tester, '/', size: size, settings: settings, scale: 1.5);
    expect(card('Quran').width, card('After-prayer athkar').width);
    await tester.leave();
  });

  testWidgets('home fills the screen, with more or fewer cards', (
    tester,
  ) async {
    for (final asks in [true, false]) {
      await open(
        tester,
        '/',
        size: const Size(376, 830),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          appearance: const AppearanceSettings(
            interfaceFont: InterfaceFont.figtree,
          ),
          fasting: FastingSettings(
            askOnHome: asks,
            plan: const FastingPlan(days: {}),
          ),
        ),
      );
      final last = find.ancestor(
        of: find.text('Memorize'),
        matching: find.byType(Card),
      );
      final bar = tester.getRect(find.byType(NavigationBar));
      expect(tester.getRect(last).bottom, closeTo(bar.top - 8, 1));
      await tester.leave();
    }
  });

  testWidgets('home fits a phone on its side, also with large text', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      await open(tester, '/', size: const Size(800, 360), scale: scale);
      expect(tester.takeException(), isNull);
      await tester.leave();
    }
  });

  testWidgets('in a wide window the buttons stay at the content', (
    tester,
  ) async {
    await open(tester, '/alarms', size: const Size(1280, 800));
    final button = tester.getRect(find.byType(FloatingActionButton));
    final title = tester.getRect(
      find.descendant(
        of: find.byType(PageTitleBar),
        matching: find.text('Alarms'),
      ),
    );
    expect(button.left, greaterThan(title.left));
    expect(button.right, lessThan(title.left + maxPageWidth));
    await tester.leave();
  });
}
