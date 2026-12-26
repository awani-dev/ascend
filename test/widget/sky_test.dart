import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ascend/app.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_painter.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:ascend/features/prayer_times/presentation/sky_stage.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

const _tromso = Place(
  point: GeoPoint(69.6496, 18.956),
  zoneId: 'Europe/Oslo',
  name: 'Tromso',
  countryCode: 'NO',
  source: LocationSource.city,
);

/// The share of the disc that is lit, and the side with more light.
Future<({double lit, bool right})> _moon(
  double phase, {
  bool isSouthern = false,
}) async {
  const size = 80;
  final recorder = ui.PictureRecorder();
  paintMoon(
    Canvas(recorder),
    const Offset(size / 2, size / 2),
    size / 2,
    phase: phase,
    lit: Colors.white,
    shade: Colors.black,
    isSouthern: isSouthern,
  );
  final image = await recorder.endRecording().toImage(size, size);
  final pixels = (await image.toByteData())!;
  var (left, right) = (0, 0);
  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      if (pixels.getUint8((y * size + x) * 4) < 128) continue;
      x < size / 2 ? left++ : right++;
    }
  }
  return (
    lit: (left + right) / (math.pi * size * size / 4),
    right: right > left,
  );
}

/// Keeps what would have been painted.
class _Recorder extends SkyAirRenderer {
  late SkyAirState last;

  @override
  void paint(Canvas canvas, SkyAirState air) => last = air;
}

/// The brightest spot in [area] of a painted picture.
double _brightest(ByteData pixels, int width, double detail, Rect area) {
  var most = 0.0;
  for (var y = area.top * detail; y < area.bottom * detail; y++) {
    for (var x = area.left * detail; x < area.right * detail; x++) {
      final at = (y.floor() * width + x.floor()) * 4;
      final color = Color.fromARGB(
        255,
        pixels.getUint8(at),
        pixels.getUint8(at + 1),
        pixels.getUint8(at + 2),
      );
      most = math.max(most, color.computeLuminance());
    }
  }
  return most;
}

void main() {
  setUpAll(initializeDateFormatting);

  test('white text meets WCAG AA on the sky at every moment', () {
    for (final place in [algiers, newYork, _tromso]) {
      final schedule = scheduleIn(place);
      for (final month in [1, 3, 6, 9, 12]) {
        final start = zones.instantAt(
          CivilDate(2026, month, 21),
          const MinuteOfDay(0),
          place.zoneId,
        );
        for (var minute = 0; minute < 24 * 60; minute += 5) {
          final sky = Sky.at(schedule, start.add(Duration(minutes: minute)));
          for (final color in [sky.top, sky.middle, sky.horizon]) {
            expect(
              1.05 / (color.computeLuminance() + 0.05),
              greaterThanOrEqualTo(4.5),
              reason: '${place.name}, month $month, minute $minute',
            );
          }
        }
      }
    }
  });

  testWidgets('clouds and light never make the text hard to read', (
    tester,
  ) async {
    const size = Size(376, 330);
    const arcHeight = 200.0;
    const detail = 0.4;
    SkyAirRenderer.detail = detail;
    final schedule = scheduleIn(algiers);
    final recorder = _Recorder();
    double contrast(double luminance) => 1.05 / (luminance + 0.05);

    await tester.runAsync(() async {
      final program = await ui.FragmentProgram.fromAsset('shaders/sky.frag');
      final shader = program.fragmentShader();
      for (var hour = 0; hour < 48; hour++) {
        // Another day, and so other clouds, for each half hour.
        final day = schedule.day(CivilDate(2026, 3, 1 + hour)).valueOrNull!;
        final before = schedule.day(day.date.addDays(-1)).valueOrNull!;
        final after = schedule.day(day.date.addDays(1)).valueOrNull!;
        final at = day.midnight.add(Duration(minutes: hour * 30));
        final (sunrise, sunset) = (day[Prayer.sunrise], day[Prayer.maghrib]);
        final isDay = !at.isBefore(sunrise) && at.isBefore(sunset);
        SkyPainter(
          frame: () => (
            sky: Sky.at(schedule, at),
            seconds: hour * 7.0,
            span: (
              start: isDay
                  ? sunrise
                  : at.isBefore(sunrise)
                  ? before[Prayer.maghrib]
                  : sunset,
              end: isDay
                  ? sunset
                  : at.isBefore(sunrise)
                  ? sunrise
                  : after[Prayer.sunrise],
              isDay: isDay,
              marks: const [],
              forbidden: const [],
            ),
            at: at,
            black: 0,
            scrolled: 0,
          ),
          air: recorder,
          arcHeight: arcHeight,
          rightToLeft: false,
          land: Colors.black,
          repaint: null,
        ).paint(Canvas(ui.PictureRecorder()), size);
        final air = recorder.last;
        final image = SkyAirRenderer.render(shader, air);
        final pixels = (await image.toByteData())!;
        double worst(Rect area) =>
            contrast(_brightest(pixels, image.width, detail, area));
        final figure = air.figure;
        final center = figure.center.dx;
        final reason = 'half hour $hour';
        expect(
          worst(air.header),
          greaterThanOrEqualTo(4.5),
          reason: '$reason, header',
        );
        // The words under the countdown are small, and its digits are large.
        expect(
          worst(
            Rect.fromLTRB(
              center - 55,
              figure.bottom - 24,
              center + 55,
              figure.bottom,
            ),
          ),
          greaterThanOrEqualTo(4.5),
          reason: '$reason, words',
        );
        expect(
          worst(figure.deflate(8)),
          greaterThanOrEqualTo(3),
          reason: '$reason, digits',
        );
        image.dispose();
      }
      shader.dispose();
    });
  });

  test('the way follows the sun: over the land by day, under it by night', () {
    for (final rightToLeft in [false, true]) {
      SkyPath path({required bool isNight}) => SkyPath(
        size: const Size(400, 340),
        arcHeight: 210,
        isNight: isNight,
        rightToLeft: rightToLeft,
      );
      for (final isNight in [false, true]) {
        final way = path(isNight: isNight);
        // On the horizon at both ends.
        expect(way.at(0).dy, closeTo(way.horizon, 0.01));
        expect(way.at(1).dy, closeTo(way.horizon, 0.01));
        expect(way.at(0).dx, rightToLeft ? 360 : 40);
        for (var t = 0.05; t < 1; t += 0.05) {
          expect(way.at(t).dy > way.horizon, isNight);
          expect(way.at(t).dy, lessThan(way.size.height - 20));
          // The finger finds the moment it touches.
          expect(way.fractionAt(way.at(t).dx), closeTo(t, 0.001));
        }
      }
    }
  });

  testWidgets('the names on the horizon stand out all night', (tester) async {
    const size = Size(376, 330);
    final schedule = scheduleIn(algiers);
    final date = CivilDate(2026, 3, 10);
    final start = schedule.day(date).valueOrNull![Prayer.maghrib];
    final end = schedule.day(date.addDays(1)).valueOrNull![Prayer.sunrise];
    SkyAirRenderer.detail = 0.4;
    await tester.runAsync(() async {
      final air = SkyAirRenderer();
      await air.load();
      const path = SkyPath(
        size: size,
        arcHeight: 200,
        isNight: true,
        rightToLeft: false,
      );
      final length = end.difference(start).inMinutes;
      for (final minute in [
        for (var minute = 0; minute < length; minute += 10) minute,
        length,
      ]) {
        final at = start.add(Duration(minutes: minute));
        final now = minute / length;
        final recorder = ui.PictureRecorder();
        SkyPainter(
          frame: () => (
            sky: Sky.at(schedule, at),
            seconds: 0,
            span: (
              start: start,
              end: end,
              isDay: false,
              marks: const [],
              forbidden: const [],
            ),
            at: at,
            black: 0,
            scrolled: 0,
          ),
          air: air,
          arcHeight: 200,
          rightToLeft: false,
          land: Colors.white,
          repaint: null,
        ).paint(Canvas(recorder), size);
        final image = await recorder.endRecording().toImage(376, 330);
        final pixels = (await image.toByteData())!;
        final horizon = path.horizon.round();
        // Isha stands under its dot, and the others over the horizon.
        const isha = 0.12;
        final under = path.at(isha) + Offset(0, 8 + path.makesWay(isha, now));
        for (final (left, top, width) in [
          (38 + path.makesWay(0, now).round(), horizon - 24, 58),
          (280 - path.makesWay(1, now).round(), horizon - 24, 58),
          (under.dx.round() - 26, under.dy.round(), 26),
        ]) {
          var sum = 0.0;
          for (var y = top; y < top + 14; y++) {
            for (var x = left; x < left + width; x++) {
              final i = (y * 376 + x) * 4;
              sum += Color.fromARGB(
                255,
                pixels.getUint8(i),
                pixels.getUint8(i + 1),
                pixels.getUint8(i + 2),
              ).computeLuminance();
            }
          }
          expect(
            1.05 / (sum / (14 * width) + 0.05),
            greaterThanOrEqualTo(4.5),
            reason: 'minute $minute, from $left',
          );
        }
        image.dispose();
      }
      air.dispose();
    });
  });

  testWidgets('at night home names the way of the sun, without a moon', (
    tester,
  ) async {
    final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 23));
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await tester.pump(const Duration(seconds: 3));
    Finder name(String text) =>
        find.descendant(of: find.byType(SkyStage), matching: find.text(text));
    final [maghrib, isha, fajr, sunrise] = [
      for (final text in ['Maghrib', 'Isha', 'Fajr', 'Sunrise'])
        tester.getCenter(name(text).last),
    ];
    expect(maghrib.dx, lessThan(isha.dx));
    expect(isha.dx, lessThan(fajr.dx));
    expect(fajr.dx, lessThan(sunrise.dx));
    expect(maghrib.dy, sunrise.dy);
    expect(isha.dy, greaterThan(maghrib.dy));
    expect(
      find.descendant(
        of: find.byType(SkyStage),
        matching: find.byType(MoonDisc),
      ),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the wind rests when the sky is out of sight', (tester) async {
    tester.view
      ..physicalSize = const Size(412, 340)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 14));
    await tester.pumpWidget(app.wrap(const AscendApp()));
    double seconds() => tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byType(SkyStage),
            matching: find.byType(CustomPaint),
          ),
        )
        .map((paint) => paint.painter)
        .whereType<SkyPainter>()
        .single
        .frame()
        .seconds;
    Future<double> passed() async {
      final before = seconds();
      await tester.pump(const Duration(seconds: 1));
      return seconds() - before;
    }

    await tester.pump(const Duration(seconds: 3));
    expect(await passed(), closeTo(1, 0.1));
    // Past the sky.
    final height = tester.getSize(find.byType(SkyStage)).height;
    final scroll = Scrollable.of(tester.element(find.byType(SkyStage))).position
      ..jumpTo(height + 1);
    await tester.pump();
    expect(await passed(), 0);
    scroll.jumpTo(100);
    await tester.pump();
    expect(await passed(), greaterThan(0.5));
    // And when the phone asks for less motion.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    expect(await passed(), 0);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  test('the sky follows the prayer times, without jumps', () {
    final schedule = scheduleIn(algiers);
    final day = schedule.day(CivilDate(2026, 3, 10)).valueOrNull!;
    expect(Sky.at(schedule, day[Prayer.dhuhr]), Sky.noon);
    expect(Sky.at(schedule, day[Prayer.maghrib]), Sky.sunset);
    expect(Sky.at(schedule, day[Prayer.isha]), Sky.night);
    expect(Sky.at(schedule, day.midnight), Sky.night);
    var before = Sky.at(schedule, day.midnight);
    for (var minute = 1; minute < 24 * 60; minute++) {
      final after = Sky.at(
        schedule,
        day.midnight.add(Duration(minutes: minute)),
      );
      expect((after.horizon.r - before.horizon.r).abs(), lessThan(0.03));
      before = after;
    }
  });

  testWidgets('the moon fills and empties with its cycle', (tester) async {
    await tester.runAsync(() async {
      final young = await _moon(0.1);
      expect(young.lit, inInclusiveRange(0.03, 0.2));
      expect(young.right, isTrue);
      expect((await _moon(0.25)).lit, closeTo(0.5, 0.1));
      expect((await _moon(0.5)).lit, greaterThan(0.95));
      final old = await _moon(0.88);
      expect(old.lit, inInclusiveRange(0.05, 0.25));
      expect(old.right, isFalse);
      // South of the equator it is lit from the other side.
      expect((await _moon(0.1, isSouthern: true)).right, isFalse);
      expect((await _moon(0.99)).lit, lessThan(0.05));
    });
  });

  test('the sun turns black step by step, and only around forbidden times', () {
    final start = DateTime.utc(2026, 3, 10, 6);
    DateTime at(num minute) =>
        start.add(Duration(seconds: (minute * 60).round()));
    final span = (
      start: start,
      end: at(700),
      isDay: true,
      marks: const <({DateTime at, String name})>[],
      forbidden: [
        (start: at(0), end: at(15)),
        (start: at(340), end: at(350)),
        (start: at(685), end: at(700)),
      ],
    );
    double black(num minute) => SkyPainter.blackness(span, at(minute));
    for (final minute in [5, 10, 340, 345, 350, 685, 695]) {
      expect(black(minute), closeTo(1, 0.01), reason: 'minute $minute');
    }
    for (final minute in [0, 30, 200, 327, 357, 500, 672]) {
      expect(black(minute), 0, reason: 'minute $minute');
    }
    for (var minute = 0.0; minute < 700; minute += 0.25) {
      expect(
        (black(minute + 0.25) - black(minute)).abs(),
        lessThan(0.2),
        reason: 'minute $minute',
      );
    }
  });

  testWidgets('the sun looks the same day and night, and goes black', (
    tester,
  ) async {
    const size = Size(376, 330);
    final start = DateTime.utc(2026, 3, 10, 6);
    final end = start.add(const Duration(hours: 12));
    // The disc from its middle to its edge.
    Future<List<Color>> disc(
      double t, {
      bool isDay = true,
      double black = 0,
      bool onPrayer = false,
    }) async {
      final recorder = ui.PictureRecorder();
      SkyPainter(
        frame: () => (
          sky: Sky.noon,
          seconds: 0,
          span: (
            start: start,
            end: end,
            isDay: isDay,
            marks: [
              if (onPrayer)
                (at: start.add(const Duration(hours: 12) * t), name: 'Asr'),
            ],
            forbidden: const [],
          ),
          at: start.add(const Duration(hours: 12) * t),
          black: black,
          scrolled: 0,
        ),
        air: _Recorder(),
        arcHeight: 200,
        rightToLeft: false,
        land: Colors.black,
        repaint: null,
      ).paint(Canvas(recorder), size);
      final image = await recorder.endRecording().toImage(376, 330);
      final pixels = (await image.toByteData())!;
      image.dispose();
      final center = SkyPath(
        size: size,
        arcHeight: 200,
        isNight: !isDay,
        rightToLeft: false,
      ).at(t);
      return [
        for (final out in [0, 5, 10])
          Color(
            0xFF000000 |
                pixels.getUint32(
                      (center.dy.round() * 376 + center.dx.round() + out) * 4,
                    ) >>
                    8,
          ),
      ];
    }

    await tester.runAsync(() async {
      final noon = await disc(0.5);
      for (final other in [
        await disc(0.2),
        await disc(0.1, isDay: false),
        await disc(0.5, isDay: false),
      ]) {
        for (final (index, color) in other.indexed) {
          expect(color.r, closeTo(noon[index].r, 0.02));
          expect(color.g, closeTo(noon[index].g, 0.02));
          expect(color.b, closeTo(noon[index].b, 0.02));
        }
      }
      for (final color in await disc(0.5, black: 1)) {
        expect(color.computeLuminance(), lessThan(0.01));
      }
      // The dot of a prayer shows on the sun, also on a black one.
      for (final isDay in [true, false]) {
        final [dot, ...] = await disc(0.7, isDay: isDay, onPrayer: true);
        expect(dot.computeLuminance(), lessThan(0.02));
      }
      final [dot, ...] = await disc(0.5, black: 1, onPrayer: true);
      expect(dot.computeLuminance(), greaterThan(0.7));
    });
  });

  testWidgets('the sun on a forbidden time says until when', (tester) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 14, 20),
      calculator: const AdhanDartCalculator(),
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    for (var i = 0; i < 24; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    final box = tester.getRect(find.byType(SkyStage));
    final gesture = await tester.startGesture(box.center);
    await gesture.moveBy(const Offset(30, 0));
    // Sunset, at the right end of the way.
    await gesture.moveTo(Offset(box.right - 40.1, box.center.dy));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('No voluntary prayers until 18:50'), findsOneWidget);
    await gesture.up();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final language in [AppLanguage.english, AppLanguage.arabic]) {
    testWidgets('dragging the sun shows other moments (${language.name})', (
      tester,
    ) async {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 14, 20),
        calculator: const AdhanDartCalculator(),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: language),
        ),
      );
      await tester.pumpWidget(app.wrap(const AscendApp()));
      Future<void> settle() async {
        for (var i = 0; i < 16; i++) {
          await tester.pump(const Duration(milliseconds: 120));
        }
      }

      await settle();
      expect(find.text('1:58:00'), findsOneWidget);
      final box = tester.getRect(find.byType(SkyStage));
      // To the end of the day: right, or left when reading from the right.
      final toEnd = language == AppLanguage.arabic ? -1.0 : 1.0;
      final gesture = await tester.startGesture(box.center);
      await gesture.moveBy(Offset(toEnd * 30, 0));
      await gesture.moveBy(Offset(toEnd * box.width / 2, 0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('1:58:00'), findsNothing);
      // Sunset itself: the clock shows Maghrib's time, and below it its name.
      expect(find.text('18:50'), findsWidgets);
      expect(
        find.descendant(
          of: find.byType(SkyStage),
          matching: find.text(
            language == AppLanguage.arabic ? 'المغرب' : 'Maghrib',
          ),
        ),
        findsOneWidget,
      );
      await gesture.up();
      await settle();
      expect(find.text('1:58:00'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
