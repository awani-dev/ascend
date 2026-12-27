import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

/// Published timetables collected by the Adhan project (MIT). Each file names
/// its source. The tolerance is the one the collectors recorded for that
/// source, and never less than one minute because sources round differently.
const Map<String, PrayerMethod> _files = {
  'Ankara-Turkey': PrayerMethod.turkiye,
  'Doha-Qatar': PrayerMethod.qatar,
  'Dubai-Gulf': PrayerMethod.dubai,
  'Kuwait-City-Kuwait': PrayerMethod.kuwait,
  'London-MoonsightingCommittee': PrayerMethod.moonsighting,
  'Makkah-UmmAlQura': PrayerMethod.ummAlQura,
  'Singapore-Singapore': PrayerMethod.singapore,
  'Tehran-Tehran': PrayerMethod.tehran,
};

MinuteOfDay _parse(String text) {
  final match = RegExp(r'^(\d+):(\d+) (AM|PM)$').firstMatch(text)!;
  final hour = int.parse(match[1]!) % 12 + (match[3] == 'PM' ? 12 : 0);
  return MinuteOfDay(hour * 60 + int.parse(match[2]!));
}

void main() {
  const calculator = AdhanDartCalculator();

  group('published timetables', () {
    for (final MapEntry(key: name, value: method) in _files.entries) {
      test(name, () {
        final json = jsonDecode(
          File('test/fixtures/timetables/$name.json').readAsStringSync(),
        ) as Map<String, dynamic>;
        final params = json['params'] as Map<String, dynamic>;
        final zone = params['timezone'] as String;
        final tolerance = math.max(1, json['variance'] as int? ?? 0);
        final settings = CalculationSettings(
          method: method,
          madhab: params['madhab'] == 'Hanafi'
              ? AsrMadhab.hanafi
              : AsrMadhab.shafi,
          highLatitude: HighLatitudeMode.middleOfNight,
        );
        final misses = <String>[];
        for (final row
            in (json['times'] as List).cast<Map<String, dynamic>>()) {
          final date = CivilDate.parse(row['date'] as String);
          final day = (calculator.compute(
            date: date,
            noon: zones.instantAt(date, const MinuteOfDay(720), zone),
            point: GeoPoint(
              (params['latitude'] as num).toDouble(),
              (params['longitude'] as num).toDouble(),
            ),
            settings: settings,
          ) as Ok<PrayerDay>).value;
          for (final prayer in Prayer.values) {
            final expected = zones.instantAt(
              date,
              _parse(row[prayer.name] as String),
              zone,
            );
            final off = day[prayer].difference(expected).inMinutes;
            if (off.abs() > tolerance) {
              misses.add('$date ${prayer.name} off by $off min');
            }
          }
        }
        expect(misses, isEmpty, reason: 'tolerance ±$tolerance min');
      });
    }
  });

  group('independent solar calculation', () {
    // The published set has no city south of the equator, so these compare
    // sunrise, noon and sunset with a separate implementation of NOAA's
    // solar equations, written here and sharing no code with the engine.
    const cities = {
      'Sydney': (GeoPoint(-33.8678, 151.2073), 'Australia/Sydney'),
      'Cape Town': (GeoPoint(-33.9258, 18.4232), 'Africa/Johannesburg'),
      'Jakarta': (GeoPoint(-6.2146, 106.8451), 'Asia/Jakarta'),
      'Oslo': (GeoPoint(59.9127, 10.7461), 'Europe/Oslo'),
      // Both sides of the date line.
      'Suva': (GeoPoint(-18.1416, 178.4419), 'Pacific/Fiji'),
      'Nukualofa': (GeoPoint(-21.1394, -175.2049), 'Pacific/Tongatapu'),
      'Adak': (GeoPoint(51.88, -176.6581), 'America/Adak'),
    };
    for (final MapEntry(key: name, value: (point, zone)) in cities.entries) {
      test('$name sunrise, noon and sunset within 2 minutes', () {
        for (var month = 1; month <= 12; month++) {
          final date = CivilDate(2026, month, 15);
          final day = (calculator.compute(
            date: date,
            noon: zones.instantAt(date, const MinuteOfDay(720), zone),
            point: point,
            settings: const CalculationSettings(),
          ) as Ok<PrayerDay>).value;
          final sun = [-1, 0, 1]
              .map((days) => _noaa(date.addDays(days), point))
              .firstWhere((sun) => zones.dateAt(sun.noon, zone) == date);
          void near(Prayer prayer, DateTime expected) => expect(
            day[prayer].difference(expected).inSeconds.abs(),
            lessThanOrEqualTo(120),
            reason: '$name $date ${prayer.name}',
          );
          near(Prayer.sunrise, sun.sunrise);
          near(Prayer.maghrib, sun.sunset);
          // Muslim World League adds one minute to Dhuhr.
          near(Prayer.dhuhr, sun.noon.add(const Duration(minutes: 1)));
          expect(zones.dateAt(day[Prayer.dhuhr], zone), date);
        }
      });
    }
  });

  group('daylight saving', () {
    test('New York times jump an hour on the clock, not in reality', () {
      final schedule = scheduleIn(newYork);
      // Clocks go forward on 8 March 2026.
      final before = schedule.day(CivilDate(2026, 3, 7)).valueOrNull!;
      final after = schedule.day(CivilDate(2026, 3, 8)).valueOrNull!;
      final elapsed = after[Prayer.dhuhr].difference(before[Prayer.dhuhr]);
      expect(elapsed.inMinutes, closeTo(24 * 60, 2));
      int clock(PrayerDay day) {
        final wall = zones.wallClock(day[Prayer.dhuhr], newYork.zoneId);
        return wall.hour * 60 + wall.minute;
      }

      expect(clock(after) - clock(before), closeTo(60, 2));
    });
  });

  test('every method gives ordered times all year in ordinary latitudes', () {
    for (final method in PrayerMethod.values) {
      final schedule = scheduleIn(
        algiers,
        settings: CalculationSettings(method: method),
      );
      expect(
        schedule.days(CivilDate(2026, 1, 1), 365).length,
        365,
        reason: method.name,
      );
    }
  });

  test('high latitudes resolve in both hemispheres at midsummer', () {
    for (final (latitude, month) in [(64.1, 6), (-54.8, 12), (69.6, 6)]) {
      final day = calculator.compute(
        date: CivilDate(2026, month, 21),
        noon: DateTime.utc(2026, month, 21, 12),
        point: GeoPoint(latitude, 10),
        settings: const CalculationSettings(),
      );
      expect(day, isA<Ok<PrayerDay>>(), reason: 'latitude $latitude');
    }
  });

  test('manual adjustments and madhab move only what they should', () {
    final plain = scheduleIn(algiers).day(CivilDate(2026, 5, 1)).valueOrNull!;
    final changed = scheduleIn(
      algiers,
      settings: const CalculationSettings(
        madhab: AsrMadhab.hanafi,
        adjustments: {Prayer.isha: 7},
      ),
    ).day(CivilDate(2026, 5, 1)).valueOrNull!;
    expect(
      changed[Prayer.isha].difference(plain[Prayer.isha]),
      const Duration(minutes: 7),
    );
    expect(changed[Prayer.asr].isAfter(plain[Prayer.asr]), isTrue);
    expect(changed[Prayer.fajr], plain[Prayer.fajr]);
  });

  test('last third and midnight split the night from Maghrib to Fajr', () {
    final schedule = scheduleIn(algiers);
    final day = schedule.day(CivilDate(2026, 5, 1)).valueOrNull!;
    final fajr = schedule.day(CivilDate(2026, 5, 2)).valueOrNull![Prayer.fajr];
    final night = fajr.difference(day[Prayer.maghrib]).inMinutes;
    expect(
      day.midnight.difference(day[Prayer.maghrib]).inMinutes,
      closeTo(night / 2, 1),
    );
    expect(fajr.difference(day.lastThird).inMinutes, closeTo(night / 3, 1));
  });
}

({DateTime sunrise, DateTime noon, DateTime sunset}) _noaa(
  CivilDate date,
  GeoPoint point,
) {
  const rad = math.pi / 180;
  final base = date.asUtcMidnight;

  ({double equation, double declination}) sunAt(DateTime at) {
    final t =
        (at.millisecondsSinceEpoch / 86400000 + 2440587.5 - 2451545) / 36525;
    final l = (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360;
    final m = 357.52911 + t * (35999.05029 - 0.0001537 * t);
    final e = 0.016708634 - t * (0.000042037 + 0.0000001267 * t);
    final c =
        math.sin(m * rad) * (1.914602 - t * (0.004817 + 0.000014 * t)) +
        math.sin(2 * m * rad) * (0.019993 - 0.000101 * t) +
        math.sin(3 * m * rad) * 0.000289;
    final omega = (125.04 - 1934.136 * t) * rad;
    final lambda = (l + c - 0.00569 - 0.00478 * math.sin(omega)) * rad;
    final epsilon =
        (23 +
            (26 + (21.448 - t * (46.815 + t * 0.00059)) / 60) / 60 +
            0.00256 * math.cos(omega)) *
        rad;
    final y = math.pow(math.tan(epsilon / 2), 2).toDouble();
    final equation =
        4 /
        rad *
        (y * math.sin(2 * l * rad) -
            2 * e * math.sin(m * rad) +
            4 * e * y * math.sin(m * rad) * math.cos(2 * l * rad) -
            0.5 * y * y * math.sin(4 * l * rad) -
            1.25 * e * e * math.sin(2 * m * rad));
    return (
      equation: equation,
      declination: math.asin(math.sin(epsilon) * math.sin(lambda)),
    );
  }

  DateTime at(double minutes) =>
      base.add(Duration(milliseconds: (minutes * 60000).round()));

  double solve(int side) {
    var minutes = 720 - 4 * point.longitude;
    for (var i = 0; i < 4; i++) {
      final sun = sunAt(at(minutes));
      final latitude = point.latitude * rad;
      final angle =
          math.acos(
            math.cos(90.833 * rad) /
                    (math.cos(latitude) * math.cos(sun.declination)) -
                math.tan(latitude) * math.tan(sun.declination),
          ) /
          rad;
      minutes = 720 - 4 * (point.longitude - side * angle) - sun.equation;
    }
    return minutes;
  }

  final noon =
      720 - 4 * point.longitude - sunAt(at(720 - 4 * point.longitude)).equation;
  return (sunrise: at(solve(-1)), noon: at(noon), sunset: at(solve(1)));
}
