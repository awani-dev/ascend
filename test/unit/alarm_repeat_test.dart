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
  final compute = AlarmTriggerCalculator(hijriOf);
  // A Tuesday.
  final today = CivilDate(2026, 3, 10);
  final noon = local(_zone, 2026, 3, 10, 12);

  Alarm alarm(
    AlarmRepeat repeat, {
    AlarmAnchor anchor = const PrayerAnchor(Prayer.fajr),
    Map<int, int> dayTimes = const {},
  }) => Alarm(
    id: const AlarmId('a'),
    anchor: anchor,
    repeat: repeat,
    dayTimes: dayTimes,
  );
  List<DateTime> rings(Alarm alarm, {int days = 60}) => compute.upcoming(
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

  test('days of a month every year, Hijri or not', () {
    final hijri = rings(
      alarm(const YearlyRepeat(1, {9, 10}, isHijri: true)),
      days: 390,
    );
    expect(hijri.map((at) => hijriOf(fixed.dateAt(at))!.day), [9, 10]);
    expect(hijri.map((at) => hijriOf(fixed.dateAt(at))!.month), [1, 1]);
    expect(
      dates(const YearlyRepeat(3, {9, 10, 12}, isHijri: false), days: 370),
      ['2026-03-12', '2027-03-09', '2027-03-10', '2027-03-12'],
    );
    expect(dates(const YearlyRepeat(3, {}, isHijri: false)), isEmpty);
  });

  test('the last ten days of Ramadan ring before each of their Fajrs', () {
    // Asked long before, and the year after.
    for (final from in [noon, local(_zone, 2027, 1, 1, 12)]) {
      final found = compute.upcoming(
        alarm: alarm(
          const YearlyRepeat(9, YearlyRepeat.lastTenDays, isHijri: true),
          anchor: const LastThirdAnchor(),
        ),
        schedule: fixed,
        now: from,
        horizonDays: 390,
        limit: 40,
      );
      final days = [for (final at in found) hijriOf(fixed.dateAt(at))!];
      expect({for (final day in days) day.month}, {9});
      expect(days.last.day, 30);
      for (final at in found) {
        expect(
          at.isBefore(fixed.day(fixed.dateAt(at)).valueOrNull![Prayer.fajr]),
          isTrue,
        );
      }
    }
  });

  test('a day that some years do not have waits for one that does', () {
    const leap = YearlyRepeat(2, {29}, isHijri: false);
    expect(leap.canSkip, isTrue);
    expect(dates(leap), ['2028-02-29']);
    expect(const YearlyRepeat(2, {28}, isHijri: false).canSkip, isFalse);
    // In this calendar the twelfth month has 30 days in leap years only.
    for (final month in [1, 3, 12]) {
      final last = rings(alarm(YearlyRepeat(month, const {30}, isHijri: true)));
      final date = hijriOf(fixed.dateAt(last.single));
      expect((date!.month, date.day), (month, 30));
    }
  });

  test('a yearly alarm is saved', () {
    final saved = AlarmRepeat.fromJson(
      const YearlyRepeat(9, {27, 1}, isHijri: true).toJson(),
    );
    expect(saved, isA<YearlyRepeat>());
    expect((saved as YearlyRepeat).month, 9);
    expect(saved.days, {1, 27});
    expect(saved.isHijri, isTrue);
  });

  test('an alarm that was limited to an occasion does not ring daily', () {
    final json = alarm(const WeeklyRepeat(WeeklyRepeat.allDays)).toJson();
    expect(Alarm.fromJson(json).enabled, isTrue);
    expect(Alarm.fromJson({...json, 'occasion': 'always'}).enabled, isTrue);
    expect(Alarm.fromJson({...json, 'occasion': 'fasting'}).enabled, isFalse);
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
      final loaded = Alarm.fromJson(saved);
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
    final weekly = Alarm.fromJson(old([1, 4])).repeat as WeeklyRepeat;
    expect(weekly.weekdays, {1, 4});
    expect(weekly.every, 1);
    expect(Alarm.fromJson(old([])).isOneTime, isTrue);
  });
}
