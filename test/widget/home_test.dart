import 'package:ascend/app.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_card.dart';
import 'package:ascend/features/prayer_times/presentation/day_times.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/prayer_strip.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

/// What the first screen shows, and when.
void main() {
  setUpAll(initializeDateFormatting);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
  }

  Future<TestApp> start(
    WidgetTester tester, {
    int hour = 13,
    bool hasPlace = true,
    bool blocked = false,
    double scale = 1,
  }) async {
    tester.view
      // The test font is wider than a real one. From 600 on, tabs move aside.
      ..physicalSize = const Size(599, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, hour),
      settings: AppSettings(onboarded: true, place: hasPlace ? algiers : null),
    );
    app.device.blocked = blocked;
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle(tester);
    return app;
  }

  Future<void> stop(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Finder inStrip(String text) =>
      find.descendant(of: find.byType(PrayerStrip), matching: find.text(text));
  Finder inList(String text) =>
      find.descendant(of: find.byType(DayTimes), matching: find.text(text));

  testWidgets('the five prayers are on the first screen, side by side', (
    tester,
  ) async {
    await start(tester);
    for (final name in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
      expect(inStrip(name), findsOneWidget);
      expect(tester.getRect(inStrip(name)).bottom, lessThan(900 - 80));
    }
    expect(inStrip('Sunrise'), findsNothing);
    expect(
      tester.getCenter(inStrip('Fajr')).dy,
      tester.getCenter(inStrip('Isha')).dy,
    );
    // It leads to the full list, with the bells.
    await tester.tap(inStrip('Asr'));
    await settle(tester);
    expect(tester.getRect(inList('Isha')).bottom, lessThan(900 - 80));
    await stop(tester);
  });

  testWidgets('large text turns the strip into rows', (tester) async {
    await start(tester, scale: 2);
    expect(
      tester.getCenter(inStrip('Fajr')).dy,
      lessThan(tester.getCenter(inStrip('Isha')).dy),
    );
    await stop(tester);
  });

  testWidgets('after Isha it shows tomorrow', (tester) async {
    await start(tester, hour: 21);
    expect(inStrip('Tomorrow'), findsOneWidget);
    await tester.tap(inStrip('Fajr'));
    await settle(tester);
    expect(
      find.descendant(
        of: find.byType(DayHeader),
        matching: find.textContaining('11'),
      ),
      findsOneWidget,
    );
    await stop(tester);
  });

  testWidgets('blocked notifications show a warning until they are allowed', (
    tester,
  ) async {
    final app = await start(tester, blocked: true);
    const warning =
        'Notifications are off for Ascend. '
        "Turn them on in your phone's settings.";
    expect(find.text(warning), findsOneWidget);
    await tester.tap(find.text(warning));
    await settle(tester);
    expect(find.byType(BlockedWarning), findsNothing);
    app.device.blocked = false;
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byType(BlockedWarning), findsOneWidget);
    expect(find.text(warning), findsNothing);
    await stop(tester);
  });

  testWidgets('athkar and tasbeeh share a row while athkar are due', (
    tester,
  ) async {
    await start(tester, hour: 17);
    final athkar = tester.getRect(find.text('Evening athkar'));
    final tasbeeh = tester.getRect(find.byType(TasbeehCard));
    expect(athkar.center.dy, inInclusiveRange(tasbeeh.top, tasbeeh.bottom));
    expect(athkar.right, lessThan(tasbeeh.left));
    await stop(tester);
  });

  testWidgets('without a city, it asks for one and the tasbeeh works', (
    tester,
  ) async {
    await start(tester, hasPlace: false);
    expect(find.widgetWithText(FilledButton, 'Choose location'), findsOne);
    expect(find.byType(TasbeehCard), findsOneWidget);
    expect(find.byType(PrayerStrip), findsNothing);
    await stop(tester);
  });
}
