import 'dart:io';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

Place _place(String name, double latitude, double longitude, String zone) =>
    Place(
      name: name,
      point: GeoPoint(latitude, longitude),
      zoneId: zone,
      source: LocationSource.manual,
    );

void main() {
  group('official timetables', () {
    final text = File('test/fixtures/timetables/official.txt')
        .readAsStringSync()
        .replaceAll('\r', '');
    for (final section in text.split('\n= ').skip(1)) {
      final [head, ...rows] = section.trim().split('\n');
      final [name, point, zone, method, allowed, _] = head.split(' | ');
      test(name, () {
        final [latitude, longitude] = point.split(' ');
        final schedule = scheduleIn(
          _place(name, double.parse(latitude), double.parse(longitude), zone),
          settings: CalculationSettings(
            method: PrayerMethod.values.byName(method),
            // The mufti of Kazakhstan follows the Hanafi school.
            madhab: method == 'kazakhstan' ? AsrMadhab.hanafi : AsrMadhab.shafi,
          ),
        );
        final misses = <String>[];
        for (final row in rows) {
          final [date, ...times] = row.split(' ');
          final day = schedule.day(CivilDate.parse(date)).valueOrNull!;
          for (final (i, time) in times.indexed) {
            if (time == '-') continue;
            final [hour, minute] = time.split(':');
            final off = day[Prayer.values[i]]
                .difference(
                  zones.instantAt(
                    CivilDate.parse(date),
                    MinuteOfDay(int.parse(hour) * 60 + int.parse(minute)),
                    zone,
                  ),
                )
                .inMinutes;
            if (off.abs() > int.parse(allowed)) {
              misses.add('$date ${Prayer.values[i].name} off by $off min');
            }
          }
        }
        expect(misses, isEmpty);
      });
    }
  });

  test('Isha at Umm al-Qura is half an hour later in Ramadan', () {
    final schedule = scheduleIn(
      _place('Makkah', 21.4225, 39.8262, 'Asia/Riyadh'),
      settings: const CalculationSettings(method: PrayerMethod.ummAlQura),
    );
    Duration afterMaghrib(CivilDate date) {
      final day = schedule.day(date).valueOrNull!;
      return day[Prayer.isha].difference(day[Prayer.maghrib]);
    }

    // Ramadan 1447 ran from 18 February to 19 March 2026.
    expect(afterMaghrib(CivilDate(2026, 2, 17)).inMinutes, 90);
    expect(afterMaghrib(CivilDate(2026, 2, 18)).inMinutes, 120);
    expect(afterMaghrib(CivilDate(2026, 3, 19)).inMinutes, 120);
    expect(afterMaghrib(CivilDate(2026, 3, 20)).inMinutes, 90);
  });

  test('near the date line, the times are those of the day there', () {
    for (final (name, latitude, longitude, zone) in const [
      ('Tonga', -21.1394, -175.2049, 'Pacific/Tongatapu'),
      ('Samoa', -13.8333, -171.7667, 'Pacific/Apia'),
      ('Fiji', -18.1416, 178.4419, 'Pacific/Fiji'),
      ('Chatham Islands', -43.9535, -176.5597, 'Pacific/Chatham'),
      ('Kiribati', 1.9836, -157.4753, 'Pacific/Kiritimati'),
      ('Adak', 51.88, -176.6581, 'America/Adak'),
      ('Anadyr', 64.7345, 177.5103, 'Asia/Anadyr'),
      ('Auckland', -36.8485, 174.7633, 'Pacific/Auckland'),
    ]) {
      final schedule = scheduleIn(_place(name, latitude, longitude, zone));
      PrayerDay? before;
      for (var i = 0; i < 366; i++) {
        final date = CivilDate(2026, 1, 1).addDays(i);
        final day = schedule.day(date).valueOrNull!;
        expect(schedule.dateAt(day[Prayer.dhuhr]), date, reason: name);
        // Nor does a day jump where the sun's noon passes midnight UTC.
        if (before case final before?) {
          for (final prayer in [Prayer.sunrise, Prayer.dhuhr, Prayer.maghrib]) {
            final step = day[prayer].difference(before[prayer]).inMinutes;
            expect(step, closeTo(24 * 60, 7), reason: '$name $date $prayer');
          }
        }
        before = day;
      }
    }
  });

  test('the shortest days in the far north have all their times', () {
    for (final (latitude, longitude, zone) in const [
      (69.65, 18.95, 'Europe/Oslo'),
      (66.5, 25.73, 'Europe/Helsinki'),
    ]) {
      final schedule = scheduleIn(_place('North', latitude, longitude, zone));
      expect(schedule.days(CivilDate(2026, 11, 1), 90).length, 90);
    }
  });

  test('own angles move Fajr and Isha', () {
    PrayerDay day(CalculationSettings settings) => scheduleIn(
      algiers,
      settings: settings,
    ).day(CivilDate(2026, 5, 1)).valueOrNull!;
    final league = day(const CalculationSettings());
    // By default the angles of the Muslim World League.
    const own = CalculationSettings(method: PrayerMethod.custom);
    expect(day(own).times, league.times);
    final wider = day(own.copyWith(fajrAngle: 19, ishaAngle: 18));
    expect(wider[Prayer.fajr].isBefore(league[Prayer.fajr]), isTrue);
    expect(wider[Prayer.isha].isAfter(league[Prayer.isha]), isTrue);
    expect(wider[Prayer.maghrib], league[Prayer.maghrib]);
  });

  test('settings from before own angles keep loading', () {
    final json = const CalculationSettings().toJson()
      ..remove('fajrAngle')
      ..['ishaAngle'] = 90;
    final loaded = CalculationSettings.fromJson(json);
    expect(loaded.fajrAngle, 18);
    expect(loaded.ishaAngle, CalculationSettings.maxAngle);
  });
}
