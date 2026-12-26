import 'package:ascend/app.dart';
import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:ascend/features/prayer_times/domain/satellites.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_compass.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_scene.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter/rendering.dart';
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
    List<Alarm> alarms = const [],
    double scale = 1,
    Place place = algiers,
    bool hasPlace = true,
    bool noCompass = false,
    SatelliteReading? heard,
  }) async {
    tester.view
      ..physicalSize = const Size(380, 800)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: AppSettings(onboarded: true, place: hasPlace ? place : null),
    );
    app.device
      ..compass = compass
      ..heard = heard;
    for (final alarm in alarms) {
      await app.services.alarms.save(alarm);
    }
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await tester.pump(const Duration(seconds: 1));
    GoRouter.of(tester.element(find.byType(NavigationBar))).go(path);
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    // It is given up on after a while.
    if (noCompass) await tester.pump(const Duration(seconds: 1));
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
    isDisturbed: false,
  );

  testWidgets('a good compass confirms the Qibla', (tester) async {
    await open(tester, '/qibla', compass: facing(Calibration.good, error: 6));
    expect(find.text('You are facing the Qibla.'), findsOneWidget);
    expect(find.text('Compass · High accuracy'), findsOneWidget);
    expect(find.text('Within about 6°'), findsOneWidget);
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
          isDisturbed: false,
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
    expect(find.byType(QiblaScene), findsOneWidget);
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
    expect(find.text('Compass · Low accuracy'), findsOneWidget);
    await close(tester);
  });

  testWidgets('an unsure one gives a rough direction and never confirms it', (
    tester,
  ) async {
    CompassSample turned(double by, {bool isDisturbed = false}) => (
      degrees: facing(Calibration.good).degrees + by,
      isTrueNorth: false,
      errorDegrees: 34,
      calibration: Calibration.good,
      isDisturbed: isDisturbed,
    );
    await open(tester, '/qibla', compass: turned(-63), scale: 2);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('~60\u00B0'), findsOneWidget);
    expect(find.text('to your right'), findsOneWidget);
    expect(find.text('Compass · Low accuracy'), findsOneWidget);
    expect(find.textContaining('off by 34°. Move the phone'), findsOneWidget);
    await close(tester);
    await open(tester, '/qibla', compass: turned(0, isDisturbed: true));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('The Qibla is roughly ahead.'), findsOneWidget);
    expect(find.text('You are facing the Qibla.'), findsNothing);
    expect(
      find.textContaining('off by 34°. Something magnetic may be'),
      findsOneWidget,
    );
    await close(tester);
  });

  group('satellites', () {
    SatelliteReading found(
      GeoPoint point, {
      double meters = 4,
      int seconds = 0,
      int? used = 12,
      int? inView = 31,
    }) => SatelliteReading(
      access: SatelliteAccess.on,
      used: used,
      inView: inView,
      fix: (point: point, accuracyMeters: meters),
      age: Duration(seconds: seconds),
    );
    SatelliteReading none(SatelliteAccess access) =>
        SatelliteReading(access: access, used: 0, inView: 7);
    Place city(GeoPoint point) => Place(
      point: point,
      zoneId: 'Africa/Algiers',
      name: 'Here',
      source: LocationSource.city,
    );
    const jeddah = GeoPoint(21.54, 39.17);

    testWidgets('say how exact they are, and how many', (tester) async {
      for (final (reading, title, text) in [
        (
          found(algiers.point),
          'Satellites · High accuracy',
          'Within 5 m · 12 of 31 used',
        ),
        (
          found(algiers.point, meters: 22),
          'Satellites · Medium accuracy',
          'Within 25 m · 12 of 31 used',
        ),
        (
          found(algiers.point, meters: 60),
          'Satellites · Low accuracy',
          'Within 60 m · 12 of 31 used',
        ),
        // An iPhone, and some others.
        (
          found(algiers.point, used: null, inView: null),
          'Satellites · High accuracy',
          'Within 5 m. This phone does not tell',
        ),
        (none(.on), 'Satellites · Searching', 'In view: 7.'),
        // The signal was lost.
        (
          found(algiers.point, seconds: 40),
          'Satellites · Searching',
          'Time since the last position: 40 seconds',
        ),
        (
          found(algiers.point, seconds: 130),
          'Satellites · Searching',
          'Time since the last position: 2 min',
        ),
        // Close to the Kaaba no signal is exact enough.
        (
          found(const GeoPoint(21.42249, 39.8252)),
          'Satellites · High accuracy',
          'Too close to the Kaaba',
        ),
        (none(.unavailable), 'Satellites', 'cannot receive satellites'),
      ]) {
        await open(tester, '/qibla', heard: reading);
        expect(find.text(title), findsOneWidget, reason: text);
        expect(find.textContaining(text), findsOneWidget);
        expect(find.textContaining('City center'), findsNothing);
        await close(tester);
      }
    });

    testWidgets('close to Makkah their absence is worth a word', (
      tester,
    ) async {
      const word = 'the Qibla can be off by up to 13°';
      await open(tester, '/qibla', heard: none(.on), place: city(jeddah));
      expect(find.textContaining(word), findsOneWidget);
      await close(tester);
      await open(tester, '/qibla', heard: found(jeddah), place: city(jeddah));
      expect(find.textContaining(word), findsNothing);
      await close(tester);
      await open(tester, '/qibla', heard: none(.on));
      expect(find.textContaining('off by'), findsNothing);
      await close(tester);
    });

    testWidgets('correct the Qibla, and leave the place alone', (tester) async {
      String angle(GeoPoint from) =>
          '${qiblaBearing(from).round()}° from north';
      // Chosen is Algiers, but the phone is in New York.
      final app = await open(
        tester,
        '/qibla',
        heard: found(newYork.point),
        noCompass: true,
      );
      expect(find.text(angle(newYork.point)), findsOneWidget);
      expect(app.store.value.place, algiers);
      await close(tester);
      // A rough or an old position is not better than the place.
      for (final reading in [
        found(newYork.point, meters: 900),
        found(newYork.point, seconds: 60),
      ]) {
        await open(tester, '/qibla', heard: reading, noCompass: true);
        expect(find.text(angle(algiers.point)), findsOneWidget);
        await close(tester);
      }
    });

    testWidgets('a tap asks for the permission, and never without one', (
      tester,
    ) async {
      final app = await open(tester, '/qibla', heard: none(.notAllowed));
      final locator = app.locator;
      expect(locator.askedForExact, 0);
      // Refused: only the settings of the phone help.
      locator.allowsExact = false;
      await tester.tap(find.text('Satellites'));
      await tester.pumpAndSettle();
      expect(locator.askedForExact, 1);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(app.device.opened, [SystemSettingsTarget.app]);
      // Allowed: it listens again.
      locator.allowsExact = true;
      app.device.heard = found(algiers.point);
      await tester.tap(find.text('Satellites'));
      await tester.pumpAndSettle();
      expect(find.text('Satellites · High accuracy'), findsOneWidget);
      await close(tester);

      final off = await open(tester, '/qibla', heard: none(.turnedOff));
      await tester.tap(find.text('Satellites'));
      await tester.pumpAndSettle();
      expect(off.locator.openedSwitch, 1);
      await close(tester);
    });

    testWidgets('rest while the app or the page is left', (tester) async {
      final app = await open(tester, '/', heard: found(algiers.point));
      final device = app.device;
      expect(device.satelliteStarts, 0);
      final router = GoRouter.of(tester.element(find.byType(NavigationBar)))
        ..go('/qibla');
      await tester.pumpAndSettle();
      expect((device.satelliteStarts, device.satelliteStops), (1, 0));
      [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pump();
      expect((device.satelliteStarts, device.satelliteStops), (1, 1));
      [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ].forEach(tester.binding.handleAppLifecycleStateChanged);
      await tester.pumpAndSettle();
      expect((device.satelliteStarts, device.satelliteStops), (2, 1));
      router.go('/');
      await tester.pumpAndSettle();
      expect((device.satelliteStarts, device.satelliteStops), (2, 2));
      await close(tester);
    });
  });

  testWidgets('without a place the Qibla page leads to choosing one', (
    tester,
  ) async {
    await open(tester, '/qibla', hasPlace: false, scale: 2);
    expect(find.text('Choose your location to see the Qibla.'), findsOneWidget);
    await tester.tap(find.text('Choose location'));
    await tester.pumpAndSettle();
    expect(find.text('Use my location'), findsOneWidget);
    await close(tester);
  });

  testWidgets('the Kaaba shows only where the compass can be trusted', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(380, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final heading = SmoothHeading(tester)..moveTo(90);

    /// The middle of the gold band, or null without one.
    Future<double?> gold(QiblaState state, double bearing) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: key,
            child: QiblaScene(
              heading: heading,
              bearing: bearing,
              state: state,
              horizon: 350,
              north: 'N',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final box =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return await tester.runAsync<double?>(() async {
        final image = await box.toImage();
        final pixels = (await image.toByteData())!;
        var (sum, count) = (0, 0);
        for (var i = 0; i < pixels.lengthInBytes; i += 4) {
          if (pixels.getUint32(i) >>> 8 != 0xE0B252) continue;
          sum += (i ~/ 4) % image.width;
          count++;
        }
        image.dispose();
        return count == 0 ? null : sum / count;
      });
    }

    expect(await gold(QiblaState.facing, 90), closeTo(190, 40));
    final right = await gold(QiblaState.turning, 105);
    expect(right, inExclusiveRange(240, 380));
    final left = await gold(QiblaState.turning, 75);
    expect(left, inExclusiveRange(0, 190));
    // Behind the user it waits at the side to turn to.
    expect(await gold(QiblaState.turning, 200), greaterThan(300));
    expect(await gold(QiblaState.turning, 340), lessThan(80));
    for (final state in [
      QiblaState.waiting,
      QiblaState.unreliable,
      QiblaState.still,
    ]) {
      expect(await gold(state, 90), isNull, reason: state.name);
    }
    await tester.pumpWidget(const SizedBox());
    heading.dispose();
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
    Alarm at(String id, int minute, AlarmRepeat repeat) => Alarm(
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
