import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ascend/app.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/presentation/alarm_sky.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_names.dart';
import 'package:ascend/features/prayer_times/presentation/sky_painter.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:ascend/features/prayer_times/presentation/sky_stage.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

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

SkySpan _spanOf(PrayerDay day) {
  final (sunrise, sunset) = (day[Prayer.sunrise], day[Prayer.maghrib]);
  final noon = sunrise.add(sunset.difference(sunrise) ~/ 2);
  return (
    start: noon.subtract(const Duration(hours: 12)),
    end: noon.add(const Duration(hours: 12)),
    sunrise: sunrise,
    sunset: sunset,
    marks: [
      for (final prayer in Prayer.values)
        if (prayer != Prayer.sunrise) (at: day[prayer], name: prayer.name),
    ],
    duha: null,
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
        final at = day[Prayer.dhuhr].add(Duration(minutes: hour * 30 - 720));
        SkyPainter(
          frame: () => (
            sky: Sky.at(schedule, at),
            seconds: hour * 7.0,
            span: _spanOf(day),
            at: at,
            scrolled: 0,
          ),
          air: recorder,
          wayHeight: 126,
          figureHeight: 88,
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
              size.height - 126 - 24,
              center + 55,
              size.height - 126,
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

  testWidgets('the words on an alarm are readable at every hour', (
    tester,
  ) async {
    const detail = 0.4;
    SkyAirRenderer.detail = detail;
    final schedule = scheduleIn(algiers);
    final recorder = _Recorder();
    await tester.runAsync(() async {
      final program = await ui.FragmentProgram.fromAsset('shaders/sky.frag');
      final shader = program.fragmentShader();
      // A short card, one with a name, and one with large text.
      for (final size in const [
        Size(344, 116),
        Size(344, 164),
        Size(344, 330),
        Size(720, 144),
      ]) {
        for (var hour = 0; hour < 48; hour++) {
          final day = schedule.day(CivilDate(2026, 3, 1 + hour)).valueOrNull!;
          final at = day[Prayer.dhuhr].add(Duration(minutes: hour * 30 - 720));
          for (final rightToLeft in [false, true]) {
            AlarmSkyPainter(
              air: recorder,
              sky: Sky.at(schedule, at),
              span: _spanOf(day),
              at: at,
              rightToLeft: rightToLeft,
            ).paint(Canvas(ui.PictureRecorder()), size);
            final image = SkyAirRenderer.render(shader, recorder.last);
            final pixels = (await image.toByteData())!;
            // Up to the switch.
            final words = rightToLeft
                ? Rect.fromLTRB(76, 14, size.width - 20, size.height - 14)
                : Rect.fromLTRB(20, 14, size.width - 76, size.height - 14);
            expect(
              1.05 / (_brightest(pixels, image.width, detail, words) + 0.05),
              greaterThanOrEqualTo(4.5),
              reason: '$size, half hour $hour, right to left: $rightToLeft',
            );
            image.dispose();
          }
        }
      }
      shader.dispose();
    });
  });

  test('the way follows the sun: over the land by day, under it by night', () {
    for (final rightToLeft in [false, true]) {
      final way = SkyPath(
        size: const Size(400, 340),
        height: 126,
        sunrise: 0.2,
        sunset: 0.8,
        rightToLeft: rightToLeft,
      );
      expect(way.at(0.2).dy, closeTo(way.horizon, 0.01));
      expect(way.at(0.8).dy, closeTo(way.horizon, 0.01));
      // It goes on where it leaves.
      expect(way.at(0).dy, closeTo(way.at(1).dy, 0.01));
      expect(way.at(0).dx, rightToLeft ? 400 : 0);
      // Without a bend, also where it crosses the horizon.
      double slope(double t) => way.at(t + 0.005).dy - way.at(t).dy;
      for (var t = 0.0; t < 0.99; t += 0.005) {
        expect(slope(t + 0.005), closeTo(slope(t), 0.1));
      }
      for (var t = 0.025; t < 1; t += 0.05) {
        expect(way.at(t).dy < way.horizon, t > 0.2 && t < 0.8);
        expect(way.at(t).dy, inInclusiveRange(340 - 126, 340 - 20));
        // The finger finds the moment it touches.
        expect(way.fractionAt(way.at(t).dx), closeTo(t, 0.001));
      }
    }
  });

  test('names stay clear of the sun, of each other and of the edges', () {
    const sizes = [Size(26, 16), Size(38, 16), Size(24, 16), Size(50, 16)];
    for (final place in [algiers, newYork, _tromso]) {
      final schedule = scheduleIn(place);
      for (final month in [1, 3, 6, 9, 12]) {
        final day = schedule.day(CivilDate(2026, month, 21)).valueOrNull;
        if (day == null) continue;
        final span = _spanOf(day);
        for (final rightToLeft in [false, true]) {
          final path = SkyPath.of(
            span,
            size: const Size(360, 126),
            height: 126,
            rightToLeft: rightToLeft,
          );
          var shown = 0;
          for (var step = 0; step <= 200; step++) {
            final names = [
              ...placeSkyNames(
                path,
                marks: [for (final mark in span.marks) span.fraction(mark.at)],
                sizes: [...sizes, const Size(26, 16)],
                now: step / 200,
              ).nonNulls,
            ];
            shown += names.length;
            final sun = Rect.fromCircle(
              center: path.at(step / 200),
              radius: 10,
            );
            for (final (index, name) in names.indexed) {
              expect(name.overlaps(sun), isFalse);
              expect(name.left, greaterThanOrEqualTo(0));
              expect(name.right, lessThanOrEqualTo(360));
              for (final other in names.skip(index + 1)) {
                expect(name.overlaps(other), isFalse);
              }
            }
          }
          // The prayer the sun is on always has its name.
          for (final (index, mark) in span.marks.indexed) {
            final names = placeSkyNames(
              path,
              marks: [for (final mark in span.marks) span.fraction(mark.at)],
              sizes: [...sizes, const Size(26, 16)],
              now: span.fraction(mark.at),
            );
            if (place == algiers) {
              expect(names[index], isNotNull, reason: '$month ${mark.name}');
            }
          }
          // Only now and then one finds no room.
          if (place == algiers) expect(shown, greaterThan(201 * 4.6));
        }
      }
    }
  });

  testWidgets('the names stand out at every hour', (tester) async {
    const size = Size(376, 330);
    final schedule = scheduleIn(algiers);
    final span = _spanOf(schedule.day(CivilDate(2026, 3, 10)).valueOrNull!);
    SkyAirRenderer.detail = 0.4;
    await tester.runAsync(() async {
      final air = SkyAirRenderer();
      await air.load();
      final path = SkyPath.of(
        span,
        size: size,
        height: 126,
        rightToLeft: false,
      );
      await (FontLoader(
        'Figtree',
      )..addFont(rootBundle.load('assets/fonts/Figtree-Variable.ttf'))).load();
      // Only the shade behind the letters.
      final words = [
        for (final name in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'])
          TextPainter(
            text: TextSpan(
              text: name,
              style: const TextStyle(
                fontFamily: 'Figtree',
                fontSize: 12,
                color: Colors.transparent,
                shadows: skyNameShadows,
              ),
            ),
            textDirection: TextDirection.ltr,
          )..layout(),
      ];
      for (var minute = 0; minute <= 24 * 60; minute += 15) {
        final at = span.start.add(Duration(minutes: minute));
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        SkyPainter(
          frame: () => (
            sky: Sky.at(schedule, at),
            seconds: 0,
            span: span,
            at: at,
            scrolled: 0,
          ),
          air: air,
          wayHeight: 126,
          figureHeight: 88,
          rightToLeft: false,
          land: Colors.white,
          repaint: null,
        ).paint(canvas, size);
        final names = placeSkyNames(
          path,
          marks: [for (final mark in span.marks) span.fraction(mark.at)],
          sizes: [for (final word in words) word.size],
          now: minute / (24 * 60),
        );
        for (final (index, name) in names.indexed) {
          if (name != null) words[index].paint(canvas, name.topLeft);
        }
        final image = await recorder.endRecording().toImage(376, 330);
        final pixels = (await image.toByteData())!;
        for (final (index, name) in names.indexed) {
          if (name == null) continue;
          var sum = 0.0;
          var count = 0;
          for (var y = name.top.ceil(); y < name.bottom; y++) {
            for (var x = name.left.ceil(); x < name.right; x++) {
              final i = (y * 376 + x) * 4;
              sum += Color.fromARGB(
                255,
                pixels.getUint8(i),
                pixels.getUint8(i + 1),
                pixels.getUint8(i + 2),
              ).computeLuminance();
              count++;
            }
          }
          expect(
            1.05 / (sum / count + 0.05),
            greaterThanOrEqualTo(4.5),
            reason: 'minute $minute, ${span.marks[index].name}',
          );
        }
        image.dispose();
      }
      air.dispose();
    });
  });

  testWidgets('home has the same five names by day and by night', (
    tester,
  ) async {
    late List<double> places;
    for (final hour in [10, 23]) {
      final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, hour));
      await tester.pumpWidget(app.wrap(const AscendApp()));
      await tester.pump(const Duration(seconds: 3));
      final centers = [
        for (final name in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'])
          tester
              .getCenter(
                find.descendant(
                  of: find.byType(SkyStage),
                  matching: find.text(name),
                ),
              )
              .dx,
      ];
      if (hour == 10) places = centers;
      expect(centers, places);
      await tester.leave();
    }
    expect(places.first, lessThan(places[1]));
  });

  test('the glow does not jump when the sun sets or rises', () {
    final schedule = scheduleIn(algiers);
    final span = _spanOf(schedule.day(CivilDate(2026, 12, 26)).valueOrNull!);
    final recorder = _Recorder();
    double powerAt(DateTime at) {
      SkyPainter(
        frame: () => (
          sky: Sky.at(schedule, at),
          seconds: 0,
          span: span,
          at: at,
          scrolled: 0,
        ),
        air: recorder,
        wayHeight: 126,
        figureHeight: 88,
        rightToLeft: false,
        land: Colors.black,
        repaint: null,
      ).paint(Canvas(ui.PictureRecorder()), const Size(376, 330));
      return recorder.last.sunPower;
    }

    for (final edge in [span.sunrise, span.sunset]) {
      for (final second in [-1, 0, 1]) {
        expect(
          powerAt(edge.add(Duration(seconds: second))),
          closeTo(0.8, 0.01),
        );
      }
    }
  });

  testWidgets('the wind rests when the sky is out of sight', (tester) async {
    tester.useWindow(const Size(412, 340));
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
    await tester.leave();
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

  testWidgets('the sun looks the same day and night', (tester) async {
    const size = Size(376, 330);
    final start = DateTime.utc(2026, 3, 10);
    const day = Duration(days: 1);
    // The disc from its middle to its edge.
    Future<List<Color>> disc(double t, {bool onPrayer = false}) async {
      final span = (
        start: start,
        end: start.add(day),
        sunrise: start.add(day * 0.25),
        sunset: start.add(day * 0.75),
        marks: [if (onPrayer) (at: start.add(day * t), name: 'Asr')],
        duha: null,
      );
      final recorder = ui.PictureRecorder();
      SkyPainter(
        frame: () => (
          sky: Sky.noon,
          seconds: 0,
          span: span,
          at: start.add(day * t),
          scrolled: 0,
        ),
        air: _Recorder(),
        wayHeight: 126,
        figureHeight: 88,
        rightToLeft: false,
        land: Colors.black,
        repaint: null,
      ).paint(Canvas(recorder), size);
      final image = await recorder.endRecording().toImage(376, 330);
      final pixels = (await image.toByteData())!;
      image.dispose();
      final center = SkyPath.of(
        span,
        size: size,
        height: 126,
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
      for (final other in [await disc(0.3), await disc(0.1), await disc(0.9)]) {
        for (final (index, color) in other.indexed) {
          expect(color.r, closeTo(noon[index].r, 0.02));
          expect(color.g, closeTo(noon[index].g, 0.02));
          expect(color.b, closeTo(noon[index].b, 0.02));
        }
      }
      // The dot of a prayer shows on the sun.
      for (final t in [0.6, 0.9]) {
        final [dot, ...] = await disc(t, onPrayer: true);
        expect(dot.computeLuminance(), lessThan(0.02));
      }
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
    // Just before sunset, which is three quarters along the way.
    await gesture.moveTo(Offset(box.left + box.width * 0.738, box.center.dy));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('No voluntary prayers until 18:50'), findsOneWidget);
    // In the hours after Asr too, with the prayer they come after.
    await gesture.moveTo(Offset(box.left + box.width * 0.67, box.center.dy));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Asr · No voluntary prayers until 18:50'), findsOneWidget);
    await gesture.up();
    await tester.leave();
  });

  testWidgets('sunrise and Duha join the way when asked for', (tester) async {
    for (final shows in [false, true]) {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 14, 20),
        calculator: const AdhanDartCalculator(),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(showsSunriseAndDuha: shows),
        ),
      );
      await tester.pumpWidget(app.wrap(const AscendApp()));
      await tester.settle(16);
      Finder inSky(String text) =>
          find.descendant(of: find.byType(SkyStage), matching: find.text(text));
      expect(inSky('Sunrise'), shows ? findsOne : findsNothing);
      expect(inSky('Duha'), shows ? findsOne : findsNothing);
      for (final name in ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha']) {
        expect(inSky(name), findsOne, reason: name);
      }
      // A sun dragged into the morning says so.
      final box = tester.getRect(find.byType(SkyStage));
      final gesture = await tester.startGesture(box.center);
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveTo(Offset(box.left + box.width * 0.38, box.center.dy));
      await tester.pump(const Duration(milliseconds: 300));
      expect(inSky('Duha'), shows ? findsWidgets : findsNothing);
      await gesture.up();
      await tester.leave();
    }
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

      await tester.settle(16);
      expect(find.text('1:58:00'), findsOneWidget);
      final box = tester.getRect(find.byType(SkyStage));
      // To the evening: right, or left when reading from the right.
      final toEnd = language == AppLanguage.arabic ? -1.0 : 1.0;
      final gesture = await tester.startGesture(box.center);
      await gesture.moveBy(Offset(toEnd * 30, 0));
      await gesture.moveTo(box.center + Offset(toEnd * box.width * 0.246, 0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('1:58:00'), findsNothing);
      // Just after sunset: Maghrib below the clock, and on the way as ever.
      expect(
        find.descendant(
          of: find.byType(SkyStage),
          matching: find.text(
            language == AppLanguage.arabic ? 'المغرب' : 'Maghrib',
          ),
        ),
        findsNWidgets(2),
      );
      await gesture.up();
      await tester.settle(16);
      expect(find.text('1:58:00'), findsOneWidget);
      await tester.leave();
    });
  }
}
