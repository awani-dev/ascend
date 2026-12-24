import 'dart:convert';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

const _zone = 'Africa/Algiers';

void main() {
  // Fajr 05:00, Maghrib 18:10 and Isha 19:40, every day.
  final schedule = scheduleIn(
    algiers,
    calculator: const FixedTimesCalculator(_zone),
  );
  HijriDate? hijriOf(CivilDate date) =>
      const TabularHijriCalendar().fromCivil(date).valueOrNull;

  // The month before Ramadan of 2027, and that Ramadan.
  final now = local(_zone, 2027, 1, 20, 12);
  final ramadan = [
    for (var i = 0; i < 70; i++)
      if (CivilDate(2027, 1, 20).addDays(i) case final date
          when hijriOf(date)!.month == 9)
        date,
  ];

  List<String> dates(
    PrayerAlarm alarm, {
    bool Function(CivilDate)? isFasted,
    int limit = 99,
  }) => [
    for (final at
        in ComputeAlarmTrigger(hijriOf, isFasted: isFasted ?? (_) => false)
            .upcoming(
              alarm: alarm,
              schedule: schedule,
              now: now,
              horizonDays: 70,
              limit: limit,
            ))
      '${schedule.dateAt(at)}',
  ];

  PrayerAlarm alarm(
    AlarmAnchor anchor,
    int minutes, {
    AlarmOccasion occasion = AlarmOccasion.ramadan,
    AlarmRepeat repeat = const WeeklyRepeat(WeeklyRepeat.allDays),
  }) => PrayerAlarm(
    id: const AlarmId('a'),
    anchor: anchor,
    direction: minutes < 0 ? AlarmDirection.before : AlarmDirection.after,
    offset: Minutes(minutes.abs()),
    repeat: repeat,
    occasion: occasion,
  );
  List<String> shifted(int days) => [
    for (final date in ramadan) '${date.addDays(days)}',
  ];

  test('a suhoor alarm rings before every fast of Ramadan and no other', () {
    expect(ramadan, hasLength(anyOf(29, 30)));
    expect(dates(alarm(const PrayerAnchor(Prayer.fajr), -45)), shifted(0));
  });

  test('iftar belongs to the day that ends', () {
    expect(dates(alarm(const PrayerAnchor(Prayer.maghrib), -10)), shifted(0));
    expect(dates(alarm(const PrayerAnchor(Prayer.maghrib), 0)), shifted(0));
  });

  test('tarawih begins the evening before the first day', () {
    for (final minutes in [-15, 0]) {
      expect(
        dates(alarm(const PrayerAnchor(Prayer.isha), minutes)),
        shifted(-1),
      );
    }
    expect(
      dates(alarm(const ClockAnchor(MinuteOfDay(23 * 60)), 0)),
      shifted(-1),
    );
  });

  test('a night alarm after midnight belongs to the day it is on', () {
    expect(dates(alarm(const LastThirdAnchor(), 0)), shifted(0));
    expect(dates(alarm(const ClockAnchor(MinuteOfDay(3 * 60)), 0)), shifted(0));
  });

  test('the days of the repeat rule still count', () {
    final fridays = dates(
      alarm(
        const PrayerAnchor(Prayer.fajr),
        -45,
        repeat: const WeeklyRepeat({DateTime.friday}),
      ),
    );
    expect(fridays, [
      for (final date in ramadan)
        if (date.weekday == DateTime.friday) '$date',
    ]);
  });

  test('on fasting days it follows the fasts, or never rings', () {
    final suhoor = alarm(
      const PrayerAnchor(Prayer.fajr),
      -45,
      occasion: AlarmOccasion.fasting,
    );
    expect(dates(suhoor), isEmpty);
    expect(
      dates(suhoor, isFasted: (d) => d.weekday == DateTime.monday, limit: 2),
      ['2027-01-25', '2027-02-01'],
    );
  });

  test('a one-time alarm waits for the occasion, then rings once', () {
    final once = alarm(
      const PrayerAnchor(Prayer.fajr),
      -45,
      repeat: const OnceRepeat(),
    );
    expect(dates(once), ['${ramadan.first}']);
  });

  test('it is saved, and alarms from before ring on every day', () {
    final saved = alarm(const PrayerAnchor(Prayer.fajr), -45);
    final json =
        jsonDecode(jsonEncode(saved.toJson())) as Map<String, Object?>;
    expect(PrayerAlarm.fromJson(json).occasion, AlarmOccasion.ramadan);
    json.remove('occasion');
    expect(PrayerAlarm.fromJson(json).occasion, AlarmOccasion.always);
  });
}
