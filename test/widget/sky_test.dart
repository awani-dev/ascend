import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ascend/core/time.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_span.dart';
import 'package:ascend/features/prayer_times/presentation/sky_view.dart';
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

SkySpan _spanOf(PrayerDay day) {
  final (sunrise, sunset) = (day[Prayer.sunrise], day[Prayer.maghrib]);
  final noon = sunrise.add(sunset.difference(sunrise) ~/ 2);
  return (
    start: noon.subtract(const Duration(hours: 12)),
    end: noon.add(const Duration(hours: 12)),
    sunrise: sunrise,
    sunset: sunset,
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
            SkyViewPainter(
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

  testWidgets('the words of the next prayer are readable at every hour', (
    tester,
  ) async {
    const detail = 0.4;
    SkyAirRenderer.detail = detail;
    final schedule = scheduleIn(algiers);
    final recorder = _Recorder();
    await tester.runAsync(() async {
      final program = await ui.FragmentProgram.fromAsset('shaders/sky.frag');
      final shader = program.fragmentShader();
      // With normal and with large text.
      for (final size in const [Size(344, 176), Size(344, 250)]) {
        for (var hour = 0; hour < 48; hour++) {
          final day = schedule.day(CivilDate(2026, 3, 1 + hour)).valueOrNull!;
          final at = day[Prayer.dhuhr].add(Duration(minutes: hour * 30 - 720));
          SkyViewPainter(
            air: recorder,
            sky: Sky.at(schedule, at),
            span: _spanOf(day),
            at: at,
            rightToLeft: false,
            openSky: 20,
          ).paint(Canvas(ui.PictureRecorder()), size);
          final image = SkyAirRenderer.render(shader, recorder.last);
          final pixels = (await image.toByteData())!;
          final bottom = size.height - SkyView.land - 20 - SkyView.belowWords;
          // The name and the time left are large text, for which 3 is enough.
          for (final (top, end, least) in [
            (12.0, 48.0, 4.5),
            (48.0, bottom, 3.0),
          ]) {
            final words = Rect.fromLTRB(20, top, size.width - 20, end);
            expect(
              1.05 / (_brightest(pixels, image.width, detail, words) + 0.05),
              greaterThanOrEqualTo(least),
              reason: '$size, half hour $hour, from $top',
            );
          }
          image.dispose();
        }
      }
      shader.dispose();
    });
  });

  test('the glow does not jump when the sun sets or rises', () {
    final schedule = scheduleIn(algiers);
    final span = _spanOf(schedule.day(CivilDate(2026, 12, 26)).valueOrNull!);
    for (final edge in [span.sunrise, span.sunset]) {
      for (final second in [-1, 0, 1]) {
        expect(
          span.lightAt(edge.add(Duration(seconds: second))).power,
          closeTo(0.8, 0.01),
        );
      }
    }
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
}
