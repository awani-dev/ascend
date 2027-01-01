import 'package:ascend/core/page_layout.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// Pages with nothing to show, and pages with little or much room.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The one of the tests is far wider than real ones.
    final inter = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/Inter-Variable.ttf'));
    await inter.load();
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
    const size = Size(320, 640);
    await open(tester, '/reliability', size: size);
    final single = height();
    await tester.leave();
    await open(tester, '/reliability', size: size, scale: 2);
    expect(height(), greaterThan(single * 2));
    expect(tester.takeException(), isNull);
    await tester.leave();
  });

  testWidgets('home fills the screen of a common phone', (tester) async {
    await open(tester, '/', size: const Size(376, 830), hour: 17);
    final last = find.ancestor(
      of: find.textContaining('Day ends in 1 h 10 min'),
      matching: find.byType(Card),
    );
    final bar = tester.getRect(find.byType(NavigationBar));
    expect(tester.getRect(last).bottom, closeTo(bar.top - 8, 1));
    await tester.leave();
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
