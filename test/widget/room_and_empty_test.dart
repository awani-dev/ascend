import 'package:ascend/app.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/prayer_times/presentation/sky_stage.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

/// Pages with nothing to show, and pages with little or much room.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final figtree = FontLoader('Figtree')
      ..addFont(rootBundle.load('assets/fonts/Figtree-Variable.ttf'));
    await figtree.load();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> open(
    WidgetTester tester,
    String path, {
    Size size = const Size(412, 915),
    double scale = 1,
    int hour = 13,
    AppSettings settings = const AppSettings(onboarded: true, place: algiers),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, hour),
      settings: settings,
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle(tester);
    if (settings.onboarded) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
      await settle(tester);
    }
  }

  Future<void> stop(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('a page that needs a place leads to where it is chosen', (
    tester,
  ) async {
    for (final path in ['/day', '/month', '/qibla']) {
      await open(tester, path, settings: const AppSettings(onboarded: true));
      await tester.tap(find.text('Choose location'));
      await settle(tester);
      expect(find.byType(LocationScreen), findsOneWidget, reason: path);
      await stop(tester);
    }
  });

  testWidgets('the setup says why it cannot go on', (tester) async {
    await open(tester, '/', settings: const AppSettings());
    await tester.tap(find.text('Continue'));
    await settle(tester);
    const missing = 'Choose your location to see prayer times.';
    expect(find.text(missing), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'alg');
    await settle(tester);
    await tester.tap(find.text('Algiers'));
    await settle(tester);
    expect(find.text(missing), findsNothing);
    expect(find.text('Algiers time'), findsOneWidget);
    await stop(tester);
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
    await stop(tester);
    await open(
      tester,
      '/reliability',
      settings: settings,
      size: size,
      scale: 2,
    );
    expect(height(), greaterThan(single * 2));
    expect(tester.takeException(), isNull);
    await stop(tester);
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
    await stop(tester);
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
      ...['21 Ramadan', 'Iftar in', 'Quran', 'Memorize', 'Dhikr counter'],
    ]) {
      expect(card(text).height, 64, reason: text);
    }
    expect(card('Quran').width, card('Memorize').width);
    await stop(tester);
    await open(tester, '/', size: size, settings: settings, scale: 1.5);
    expect(card('Quran').width, card('Dhikr counter').width);
    await stop(tester);
  });

  testWidgets('on its side the sky leaves half the height to the rest', (
    tester,
  ) async {
    await open(tester, '/', size: const Size(800, 360));
    expect(tester.getSize(find.byType(SkyStage)).height, lessThan(180));
    await stop(tester);
    // Neither large text nor another moment of the day breaks the line.
    await open(tester, '/', size: const Size(800, 360), scale: 2);
    final drag = await tester.startGesture(
      tester.getCenter(find.byType(SkyStage)) + const Offset(0, 30),
    );
    await drag.moveBy(const Offset(60, 0));
    await drag.moveBy(const Offset(60, 0));
    await tester.pump();
    await drag.up();
    await settle(tester);
    expect(tester.takeException(), isNull);
    await stop(tester);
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
    await stop(tester);
  });
}
