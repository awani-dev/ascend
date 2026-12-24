import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

const _zone = 'Africa/Algiers';

void main() {
  final fixed = scheduleIn(
    algiers,
    calculator: const FixedTimesCalculator(_zone),
  );
  HijriDate? hijriOf(CivilDate date) =>
      const TabularHijriCalendar().fromCivil(date).valueOrNull;
  final compute = ComputeAlarmTrigger(hijriOf, isFasted: (_) => false);
  // A Tuesday.
  final today = CivilDate(2026, 3, 10);
  final noon = local(_zone, 2026, 3, 10, 12);

  PrayerAlarm alarm(
    AlarmRepeat repeat, {
    AlarmAnchor anchor = const PrayerAnchor(Prayer.fajr),
    Map<int, int> dayTimes = const {},
  }) => PrayerAlarm(
    id: const AlarmId('a'),
    anchor: anchor,
    repeat: repeat,
    dayTimes: dayTimes,
  );
  List<DateTime> rings(PrayerAlarm alarm, {int days = 60}) => compute.upcoming(
    alarm: alarm,
    schedule: fixed,
    now: noon,
    horizonDays: days,
  );
  List<String> dates(AlarmRepeat repeat, {int days = 60}) => [
    for (final at in rings(alarm(repeat), days: days)) '${fixed.dateAt(at)}',
  ];

  test('every two weeks counts from its start', () {
    expect(
      dates(
        WeeklyRepeat(const {DateTime.friday}, every: 2, start: today),
        days: 40,
      ),
      ['2026-03-13', '2026-03-27', '2026-04-10'],
    );
    expect(
      dates(
        WeeklyRepeat(
          const {DateTime.monday, DateTime.friday},
          every: 2,
          start: today.addDays(7),
        ),
        days: 40,
      ).take(3),
      ['2026-03-20', '2026-03-23', '2026-04-03'],
    );
  });

  test('every few days', () {
    expect(dates(IntervalRepeat(3, today), days: 10), [
      '2026-03-13',
      '2026-03-16',
      '2026-03-19',
    ]);
  });

  test('days of the month, skipping months that are too short', () {
    expect(dates(const MonthlyRepeat({31}, isHijri: false), days: 100), [
      '2026-03-31',
      '2026-05-31',
    ]);
  });

  test('days of the Hijri month', () {
    final found = rings(
      alarm(const MonthlyRepeat({13, 14, 15}, isHijri: true)),
    );
    expect(found, hasLength(6));
    expect(found.map((at) => hijriOf(fixed.dateAt(at))!.day), [
      13,
      14,
      15,
      13,
      14,
      15,
    ]);
  });

  test('only the chosen dates, ignoring those that passed', () {
    expect(
      dates(
        DatesRepeat({today.addDays(-3), today.addDays(20), today.addDays(2)}),
      ),
      ['2026-03-12', '2026-03-30'],
    );
    expect(dates(DatesRepeat({today.addDays(-3)})), isEmpty);
    expect(dates(const WeeklyRepeat({})), isEmpty);
  });

  test('a rare alarm still gives its next ring, beyond the horizon', () {
    final far = DatesRepeat({today.addDays(200), today.addDays(210)});
    expect(dates(far, days: 14), ['2026-09-26']);
  });

  test('each day can have its own time', () {
    final own = alarm(
      const WeeklyRepeat({DateTime.wednesday, DateTime.friday}),
      dayTimes: const {DateTime.friday: 20},
    );
    expect(rings(own, days: 5), [
      local(_zone, 2026, 3, 11, 4, 30),
      local(_zone, 2026, 3, 13, 5, 20),
    ]);
  });

  test('a clock alarm rings at its time on the wall', () {
    final clock = alarm(
      const WeeklyRepeat(WeeklyRepeat.allDays),
      anchor: const ClockAnchor(MinuteOfDay(7 * 60 + 15)),
      dayTimes: const {DateTime.thursday: 9 * 60},
    );
    expect(rings(clock, days: 2), [
      local(_zone, 2026, 3, 11, 7, 15),
      local(_zone, 2026, 3, 12, 9),
    ]);
    // Clocks go forward in New York on 8 March 2026.
    final city = scheduleIn(
      newYork,
      calculator: const FixedTimesCalculator('America/New_York'),
    );
    expect(
      compute.next(
        alarm: clock,
        schedule: city,
        now: local('America/New_York', 2026, 3, 7, 12),
      ),
      local('America/New_York', 2026, 3, 8, 7, 15),
    );
  });

  test('every kind survives storage', () {
    for (final repeat in [
      const OnceRepeat(),
      WeeklyRepeat(const {2, 5}, every: 2, start: today),
      IntervalRepeat(10, today),
      const MonthlyRepeat({1, 15}, isHijri: true),
      DatesRepeat({today}),
    ]) {
      final saved = alarm(
        repeat,
        anchor: const ClockAnchor(MinuteOfDay(1)),
        dayTimes: const {2: 90},
      ).toJson();
      final loaded = PrayerAlarm.fromJson(saved);
      expect(loaded.repeat.runtimeType, repeat.runtimeType);
      expect(loaded.toJson(), saved);
    }
  });

  test('alarms saved by earlier versions still load', () {
    Map<String, Object?> old(List<int> weekdays) =>
        alarm(const OnceRepeat()).toJson()
          ..remove('repeat')
          ..remove('dayTimes')
          ..['weekdays'] = weekdays;
    final weekly = PrayerAlarm.fromJson(old([1, 4])).repeat as WeeklyRepeat;
    expect(weekly.weekdays, {1, 4});
    expect(weekly.every, 1);
    expect(PrayerAlarm.fromJson(old([])).isOneTime, isTrue);
  });
}
