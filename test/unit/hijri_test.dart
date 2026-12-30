import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/hijri/data/umm_al_qura_calendar.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  const zone = 'Africa/Algiers';
  final schedule = scheduleIn(
    algiers,
    calculator: const FixedTimesCalculator(zone),
  );
  final effective = HijriDateResolver(hijriCalendarFor(HijriSystem.ummAlQura));
  HijriDate? at(DateTime now, {int adjustment = 0}) => effective
      .dateAt(schedule: schedule, now: now, adjustment: adjustment)
      .valueOrNull;

  // Maghrib is 18:10 every day here. 1 Ramadan 1447 is 18 February 2026.
  group('the date changes at Maghrib', () {
    test('before Maghrib it is the civil day', () {
      expect(at(local(zone, 2026, 2, 20, 12)), const HijriDate(1447, 9, 3));
      expect(
        at(
          local(zone, 2026, 2, 20, 18, 10).subtract(const Duration(seconds: 1)),
        ),
        const HijriDate(1447, 9, 3),
      );
    });

    test('at Maghrib exactly it is the next day', () {
      expect(at(local(zone, 2026, 2, 20, 18, 10)), const HijriDate(1447, 9, 4));
      expect(at(local(zone, 2026, 2, 20, 23, 59)), const HijriDate(1447, 9, 4));
    });

    test('after midnight it does not advance again', () {
      expect(at(local(zone, 2026, 2, 21, 0)), const HijriDate(1447, 9, 4));
      expect(at(local(zone, 2026, 2, 21, 18, 9)), const HijriDate(1447, 9, 4));
      expect(at(local(zone, 2026, 2, 21, 18, 10)), const HijriDate(1447, 9, 5));
    });

    test('month rollover: Ramadan begins on the evening of 17 February', () {
      expect(at(local(zone, 2026, 2, 17, 18, 9))!.month, 8);
      expect(at(local(zone, 2026, 2, 17, 18, 10)), const HijriDate(1447, 9, 1));
    });

    test('year rollover: 1448 begins on the evening of 15 June', () {
      expect(at(local(zone, 2026, 6, 15, 18, 9))!.year, 1447);
      expect(at(local(zone, 2026, 6, 15, 18, 10)), const HijriDate(1448, 1, 1));
    });

    test('manual offset shifts by whole days on both sides', () {
      final noon = local(zone, 2026, 2, 20, 12);
      final evening = local(zone, 2026, 2, 20, 19);
      expect(at(noon, adjustment: -2), const HijriDate(1447, 9, 1));
      expect(at(noon, adjustment: 2), const HijriDate(1447, 9, 5));
      expect(at(evening, adjustment: -1), const HijriDate(1447, 9, 3));
    });
  });

  group('calendars', () {
    test('Umm al-Qura reports dates outside its table', () {
      expect(
        const UmmAlQuraCalendar().fromCivil(CivilDate(1850, 1, 1)),
        isA<Err<HijriDate>>(),
      );
      expect(
        const UmmAlQuraCalendar().fromCivil(CivilDate(2100, 1, 1)),
        isA<Err<HijriDate>>(),
      );
    });

    test('the default falls back to the tabular calendar there', () {
      final date = CivilDate(2100, 1, 1);
      expect(
        hijriCalendarFor(HijriSystem.ummAlQura).fromCivil(date).valueOrNull,
        const TabularHijriCalendar().fromCivil(date).valueOrNull,
      );
    });

    test('tabular matches known conversions', () {
      const calendar = TabularHijriCalendar();
      // The epoch: 1 Muharram 1 AH, 19 July 622 in the Gregorian calendar.
      expect(
        calendar.fromCivil(CivilDate(622, 7, 19)).valueOrNull,
        const HijriDate(1, 1, 1),
      );
      expect(
        calendar.fromCivil(CivilDate(622, 7, 18)).failureOrNull,
        isA<HijriDateOutOfRange>(),
      );
      expect(
        calendar.fromCivil(CivilDate(2000, 1, 1)).valueOrNull,
        const HijriDate(1420, 9, 24),
      );
    });

    test('both calendars advance one day at a time and stay within 2 days', () {
      const table = UmmAlQuraCalendar();
      const tabular = TabularHijriCalendar();
      int ordinal(HijriDate d) => d.year * 360 + d.month * 30 + d.day;
      HijriDate? previous;
      for (var i = 0; i < 365 * 60; i++) {
        final date = CivilDate(1990, 1, 1).addDays(i);
        final a = table.fromCivil(date).valueOrNull!;
        final b = tabular.fromCivil(date).valueOrNull!;
        expect((ordinal(a) - ordinal(b)).abs(), lessThanOrEqualTo(3));
        if (previous case final p?) {
          final nextDay = a.day == p.day + 1 && a.month == p.month;
          final nextMonth = a.day == 1 && (p.day == 29 || p.day == 30);
          expect(nextDay || nextMonth, isTrue, reason: '$p then $a');
        }
        previous = a;
      }
    });
  });

  test('key dates', () {
    expect(
      IslamicEvent.on(const HijriDate(1447, 9, 1)),
      IslamicEvent.ramadanStart,
    );
    expect(
      IslamicEvent.on(const HijriDate(1447, 10, 1)),
      IslamicEvent.eidAlFitr,
    );
    expect(IslamicEvent.on(const HijriDate(1447, 12, 9)), IslamicEvent.arafah);
    expect(IslamicEvent.on(const HijriDate(1448, 1, 10)), IslamicEvent.ashura);
    expect(IslamicEvent.on(const HijriDate(1447, 9, 14)), isNull);
  });

  test('a month in either calendar, wherever it is entered', () {
    HijriDate? hijriOf(CivilDate date) =>
        effective.forDaytimeOf(date).valueOrNull;
    for (final day in [18, 25, 28]) {
      final span = MonthSpan.hijri(CivilDate(2026, 2, day), hijriOf)!;
      expect(span.first, CivilDate(2026, 2, 18));
      expect(span.length, 30);
    }
    // Every month is followed by the first day of the next.
    var span = MonthSpan.hijri(CivilDate(2026, 1, 1), hijriOf)!;
    for (var i = 0; i < 24; i++) {
      expect(hijriOf(span.first)!.day, 1);
      expect(hijriOf(span.last)!.day, span.length);
      span = MonthSpan.hijri(span.last.addDays(1), hijriOf)!;
    }
    final february = MonthSpan.gregorian(CivilDate(2028, 2, 10));
    expect(february.last, CivilDate(2028, 2, 29));
    expect(february.contains(CivilDate(2028, 3, 1)), isFalse);
  });

  test('each fast has its own days, and none is on a forbidden day', () {
    final days = <FastDay, List<String>>{};
    for (var month = 1; month <= 12; month++) {
      for (var day = 1; day <= 30; day++) {
        final date = HijriDate(1448, month, day);
        final fast = FastDay.on(date);
        if (fast != null) (days[fast] ??= []).add('$month-$day');
        if (FastDay.isForbidden(date)) expect(fast, isNull, reason: '$date');
      }
    }
    expect(days[FastDay.ramadan], [for (var d = 1; d <= 30; d++) '9-$d']);
    expect(days[FastDay.shawwal], [for (var d = 2; d <= 7; d++) '10-$d']);
    expect(days[FastDay.arafah], ['12-9']);
    expect(days[FastDay.ashura], ['1-9', '1-10']);
    // Not in Ramadan, nor on 13 Dhu al-Hijjah, a day of Tashriq.
    expect(days[FastDay.whiteDays], [
      for (var month = 1; month <= 12; month++)
        for (var day = 13; day <= 15; day++)
          if (month != 9 && (month, day) != (12, 13)) '$month-$day',
    ]);
    for (final (month, day) in [(10, 1), (12, 10), (12, 13)]) {
      expect(FastDay.isForbidden(HijriDate(1447, month, day)), isTrue);
    }
  });

  group('upcoming holidays', () {
    HijriDate? hijri(CivilDate date) =>
        hijriCalendarFor(HijriSystem.ummAlQura).fromCivil(date).valueOrNull;

    test('lists each yearly event once, soonest first', () {
      final events = IslamicEvent.upcoming(CivilDate(2026, 3, 10), hijri);
      expect(events.map((e) => e.event), [
        IslamicEvent.eidAlFitr,
        IslamicEvent.arafah,
        IslamicEvent.eidAlAdha,
        IslamicEvent.newYear,
        IslamicEvent.ashura,
        IslamicEvent.ramadanStart,
      ]);
      // 1 Ramadan 1447 was 18 February, and the month had 30 days.
      expect(events.first.date, CivilDate(2026, 3, 20));
      expect(events.first.daysAway, 10);
    });

    test('skipping days finds the same dates as checking every day', () {
      for (var start = 0; start < 400; start += 7) {
        final from = CivilDate(2026, 1, 1).addDays(start);
        final expected = <IslamicEvent, CivilDate>{};
        for (var i = 0; i <= 355; i++) {
          final date = from.addDays(i);
          final event = IslamicEvent.on(hijri(date)!);
          if (event == null) continue;
          expected.putIfAbsent(event, () => date);
        }
        final events = IslamicEvent.upcoming(from, hijri);
        expect({for (final e in events) e.event: e.date}, expected);
      }
    });

    test('an event today counts, and is not repeated', () {
      final events = IslamicEvent.upcoming(CivilDate(2026, 3, 20), hijri);
      expect(events.first.event, IslamicEvent.eidAlFitr);
      expect(events.first.daysAway, 0);
      expect(events, hasLength(6));
    });
  });
}
