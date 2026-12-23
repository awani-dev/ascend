import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ascend/app.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_arc.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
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
      final box = tester.getRect(find.byType(SkyArc));
      // To the end of the day: right, or left when reading from the right.
      final toEnd = language == AppLanguage.arabic ? -1.0 : 1.0;
      final gesture = await tester.startGesture(box.center);
      await gesture.moveBy(Offset(toEnd * 30, 0));
      await gesture.moveBy(Offset(toEnd * box.width / 2, 0));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('1:58:00'), findsNothing);
      // Sunset itself: the clock shows Maghrib's time.
      expect(find.text('18:50'), findsWidgets);
      await gesture.up();
      await settle();
      expect(find.text('1:58:00'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
