import 'package:ascend/app.dart';
import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_compass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  Future<TestApp> open(
    WidgetTester tester,
    String path, {
    CompassSample? compass,
    List<PrayerAlarm> alarms = const [],
    double scale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(380, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));
    app.device.compass = compass;
    for (final alarm in alarms) {
      await app.services.alarms.save(alarm);
    }
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await tester.pump(const Duration(seconds: 1));
    GoRouter.of(tester.element(find.byType(NavigationBar))).go(path);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(tester.takeException(), isNull);
    return app;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  CompassSample facing(Calibration calibration, {double? error}) => (
    // The fake field turns magnetic north two degrees to the east.
    degrees: qiblaBearing(algiers.point) - 2,
    isTrueNorth: false,
    errorDegrees: error,
    calibration: calibration,
    field: 44,
  );

  testWidgets('a good compass confirms the Qibla', (tester) async {
    await open(tester, '/qibla', compass: facing(Calibration.good, error: 6));
    expect(find.text('You are facing the Qibla.'), findsOneWidget);
    expect(find.text('High accuracy · Within about 6°'), findsOneWidget);
    await close(tester);
  });

  testWidgets('it says how far to turn, and to which side', (tester) async {
    for (final (turned, says) in [
      (-33.0, 'to your right'),
      (50.0, 'to your left'),
    ]) {
      final ahead = facing(Calibration.good, error: 6);
      await open(
        tester,
        '/qibla',
        scale: 2,
        compass: (
          degrees: ahead.degrees + turned,
          isTrueNorth: false,
          errorDegrees: 6,
          calibration: Calibration.good,
          field: 44,
        ),
      );
      expect(find.text('${turned.abs().round()}\u00B0'), findsOneWidget);
      expect(find.text(says), findsOneWidget);
      expect(find.text('You are facing the Qibla.'), findsNothing);
      await close(tester);
    }
  });

  testWidgets('without a compass the angle is given', (tester) async {
    await open(tester, '/qibla');
    // Not claimed before the sensor had time to answer.
    expect(find.textContaining('has no compass'), findsNothing);
    // The dial does not wait for the sensor.
    expect(find.byType(QiblaCompass), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(find.textContaining('has no compass'), findsOneWidget);
    expect(find.textContaining('° from north'), findsOneWidget);
    expect(find.textContaining('accuracy'), findsNothing);
    await close(tester);
  });

  testWidgets('an unreliable compass does not', (tester) async {
    await open(tester, '/qibla', compass: facing(Calibration.poor), scale: 2);
    expect(find.text('You are facing the Qibla.'), findsNothing);
    expect(find.text('Low accuracy'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a finger on the button already wakes the compass', (
    tester,
  ) async {
    final app = await open(
      tester,
      '/',
      compass: facing(Calibration.good, error: 6),
    );
    expect(app.device.compassStarts, 0);
    final touch = await tester.startGesture(
      tester.getCenter(find.byIcon(Icons.explore_outlined)),
    );
    await tester.pump(const Duration(milliseconds: 80));
    expect(app.device.compassStarts, 1);
    await touch.up();
    await tester.pump();
    await tester.pump();
    // The direction is known as the page opens, not after.
    expect(find.text('You are facing the Qibla.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(app.device.compassStarts, 1);
    expect(find.text('You are facing the Qibla.'), findsOneWidget);
    await close(tester);
  });

  testWidgets('each alarm says how long until it rings', (tester) async {
    PrayerAlarm at(String id, int minute, AlarmRepeat repeat) => PrayerAlarm(
      id: AlarmId(id),
      anchor: ClockAnchor(MinuteOfDay(minute)),
      repeat: repeat,
    );
    await open(
      tester,
      '/alarms',
      alarms: [
        // It is Tuesday, 13:00.
        at('a', 14 * 60 + 5, const WeeklyRepeat({2})),
        at('b', 9 * 60, const OnceRepeat()),
        at('c', 15 * 60, const WeeklyRepeat({5})),
      ],
    );
    expect(find.text('Rings in 1 hour 5 minutes'), findsOneWidget);
    expect(find.text('Rings in 20 hours'), findsOneWidget);
    expect(find.text('Rings in 3 days 2 hours'), findsOneWidget);
    await close(tester);
  });

  testWidgets('tabs move their icon, and back returns home', (tester) async {
    await open(tester, '/');
    double progress(Glyph glyph) => tester
        .widgetList<DrawnIcon>(
          find.descendant(
            of: find.byType(NavigationBar),
            matching: find.byType(DrawnIcon),
          ),
        )
        .firstWhere((icon) => icon.glyph == glyph)
        .progress;
    int current() =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    expect(current(), 2);
    for (final (index, glyph) in [(0, Glyph.book), (3, Glyph.alarm)]) {
      await tester.tap(find.byType(NavigationDestination).at(index));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(current(), index);
      expect(progress(glyph), inExclusiveRange(0, 1));
      await tester.pump(const Duration(seconds: 1));
      expect(progress(glyph), 1);
    }
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    expect(current(), 2);
    await close(tester);
  });
}
