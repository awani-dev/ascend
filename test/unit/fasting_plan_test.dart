import 'dart:convert';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/data/umm_al_qura_calendar.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:flutter_test/flutter_test.dart';

HijriDate? _hijri(CivilDate date) =>
    hijriCalendarFor(HijriSystem.ummAlQura).fromCivil(date).valueOrNull;

/// The Hijri days that [plan] has in a year from 1 Muharram 1448.
List<String> _days(FastingPlan plan) => [
  for (var i = 0; i < 354; i++)
    if (_start.addDays(i) case final date
        when plan.includes(date, _hijri(date)))
      if (_hijri(date)! case final hijri) '${hijri.month}-${hijri.day}',
];

final _start = () {
  var date = CivilDate(2026, 6, 1);
  while (_hijri(date) != const HijriDate(1448, 1, 1)) {
    date = date.addDays(1);
  }
  return date;
}();

void main() {
  FastingPlan only(FastDay day) => FastingPlan(days: {day});

  test('each Hijri fast has its own days', () {
    expect(_days(only(FastDay.arafah)), ['12-9']);
    expect(_days(only(FastDay.ashura)), ['1-9', '1-10']);
    expect(_days(only(FastDay.shawwal)), [
      for (var day = 2; day <= 7; day++) '10-$day',
    ]);
    expect(_days(only(FastDay.ramadan)).toSet().length, anyOf(29, 30));
    expect(_days(only(FastDay.ramadan)), everyElement(startsWith('9-')));
  });

  test('White Days leave out Ramadan and the 13th of Dhu al-Hijjah', () {
    expect(_days(only(FastDay.whiteDays)), [
      for (var month = 1; month <= 12; month++)
        for (var day = 13; day <= 15; day++)
          if (month != 9 && (month, day) != (12, 13)) '$month-$day',
    ]);
  });

  test('parts add up, and a day in two of them counts once', () {
    const weekly = FastingPlan(days: {}, weekdays: FastingPlan.mondayThursday);
    const both = FastingPlan(
      days: {FastDay.whiteDays},
      weekdays: FastingPlan.mondayThursday,
    );
    expect(_days(both).toSet(), {
      ..._days(weekly),
      ..._days(only(FastDay.whiteDays)),
    });
    expect(_days(both).toSet().length, _days(both).length);
  });

  test('no part ever falls on Eid or the days of Tashriq', () {
    final all = FastingPlan(
      days: FastDay.values.toSet(),
      weekdays: const {1, 2, 3, 4, 5, 6, 7},
      everyOtherDay: _start,
    );
    const forbidden = {'10-1', '12-10', '12-11', '12-12', '12-13'};
    expect(_days(all).toSet().intersection(forbidden), isEmpty);
    expect(_days(all), hasLength(354 - forbidden.length));
    // Not even as a single day.
    for (var i = 0; i < 354; i++) {
      final date = _start.addDays(i);
      if (!FastingPlan.isForbidden(_hijri(date))) continue;
      final plan = const FastingPlan(days: {})
          .toggled(date, _hijri(date), today: _start);
      expect(plan.changes, isEmpty);
      expect(
        FastingPlan(changes: {date: true}).includes(date, _hijri(date)),
        isFalse,
      );
    }
  });

  test('the fast of Dawud is every other day', () {
    final day = CivilDate(2026, 7, 20);
    final plan = FastingPlan(days: const {}, everyOtherDay: day);
    expect(
      [for (var i = 0; i < 6; i++) plan.includes(day.addDays(i), null)],
      [true, false, true, false, true, false],
    );
  });

  test('a single day is added, left out and put back', () {
    const base = FastingPlan(days: {}, weekdays: {DateTime.monday});
    final monday = CivilDate(2026, 7, 20);
    final tuesday = monday.addDays(1);
    FastingPlan tap(FastingPlan plan, CivilDate date) =>
        plan.toggled(date, _hijri(date), today: monday);
    final changed = tap(tap(base, monday), tuesday);
    expect(changed.includes(monday, _hijri(monday)), isFalse);
    expect(changed.includes(tuesday, _hijri(tuesday)), isTrue);
    // The other Mondays stay.
    expect(changed.includes(monday.addDays(7), null), isTrue);
    expect(tap(tap(changed, monday), tuesday).changes, isEmpty);
    // Changes in the past are dropped with the next one.
    final later = changed.toggled(
      monday.addDays(9),
      null,
      today: monday.addDays(8),
    );
    expect(later.changes.keys, [monday.addDays(9)]);
  });

  test('finds the next day, also far away, and none in an empty plan', () {
    final from = CivilDate(2026, 12, 24);
    expect(const FastingPlan(days: {}).next(from, _hijri), isNull);
    expect(const FastingPlan(days: {}, weekdays: {4}).next(from, _hijri), from);
    final arafah = only(FastDay.arafah).next(from, _hijri)!;
    expect(_hijri(arafah), const HijriDate(1448, 12, 9));
  });

  test('warns of a Friday by itself', () {
    FastingPlan on(Set<int> days) => FastingPlan(weekdays: days);
    expect(on({5}).hasLoneFriday, isTrue);
    expect(on({1, 5}).hasLoneFriday, isTrue);
    expect(on({4, 5}).hasLoneFriday, isFalse);
    expect(on({5, 6}).hasLoneFriday, isFalse);
    expect(on({1, 4}).hasLoneFriday, isFalse);
  });

  test('the choices of earlier versions carry over', () {
    final old = jsonDecode(
      '{"days": ["ramadan", "mondayThursday", "whiteDays"]}',
    ) as Map<String, Object?>;
    final plan = FastingPlan.fromJson(old);
    expect(plan.days, {FastDay.ramadan, FastDay.whiteDays});
    expect(plan.weekdays, {DateTime.monday, DateTime.thursday});
    expect(plan.everyOtherDay, isNull);
    expect(plan.changes, isEmpty);
  });

  test('a planned day counts without an answer, and a no still wins', () {
    final day = CivilDate(2026, 7, 20);
    FastingStatus at({bool? answer}) => FastingStatus.resolve(
      answer: answer == null ? null : (day: day, fasting: answer),
      today: day,
      now: DateTime.utc(2026, 7, 20, 12),
      fajr: DateTime.utc(2026, 7, 20, 3),
      maghrib: DateTime.utc(2026, 7, 20, 19),
      isPlanned: true,
    );
    expect(at(), FastingStatus.fasting);
    expect(at(answer: false), FastingStatus.notFasting);
    FastingDays days(FastingAnswer? answer) => FastingDays(
      plan: const FastingPlan(weekdays: {DateTime.monday}),
      hijriOf: _hijri,
      answer: answer,
    );
    expect(days(null).isFasted(day), isTrue);
    expect(days((day: day, fasting: false)).isFasted(day), isFalse);
    // The no was for that day only.
    expect(days((day: day, fasting: false)).isFasted(day.addDays(7)), isTrue);
  });

  test('cautions about a lone Friday and the end of Shaaban', () {
    final today = CivilDate(2026, 7, 20);
    final friday = CivilDate(2026, 7, 24);
    Set<FastCaution> of(FastingPlan plan) => plan.cautions(today, _hijri);
    final lone = FastingPlan(changes: {friday: true});
    expect(of(lone), {FastCaution.loneFriday});
    expect(
      of(FastingPlan(changes: {friday: true, friday.addDays(1): true})),
      isEmpty,
    );
    expect(
      of(FastingPlan(weekdays: const {4}, changes: {friday: true})),
      isEmpty,
    );
    final ramadan = only(FastDay.ramadan).next(today, _hijri)!;
    for (final (before, isWarned) in [(1, true), (2, true), (3, false)]) {
      final date = ramadan.addDays(-before);
      expect(
        of(FastingPlan(changes: {date: true})),
        isWarned
            ? contains(FastCaution.beforeRamadan)
            : isNot(contains(FastCaution.beforeRamadan)),
        reason: '$before days before',
      );
      // Those who always fast that weekday go on.
      expect(of(FastingPlan(weekdays: {date.weekday})), isEmpty);
    }
    expect(const FastingPlan(weekdays: {1, 2, 3, 4, 5, 6, 7}).isEveryDay, true);
  });

  test('nobody fasts on Eid, whatever was answered', () {
    var eid = _start;
    while (_hijri(eid) != const HijriDate(1448, 10, 1)) {
      eid = eid.addDays(1);
    }
    final noon = DateTime.utc(eid.year, eid.month, eid.day, 12);
    FastingStatus at(DateTime now) => FastingStatus.resolve(
      answer: (day: eid, fasting: true),
      today: eid,
      now: now,
      fajr: noon.subtract(const Duration(hours: 7)),
      maghrib: noon.add(const Duration(hours: 6)),
      isForbidden: true,
    );
    expect(at(noon), FastingStatus.forbidden);
    expect(at(noon.add(const Duration(hours: 7))), FastingStatus.dayOver);
    final days = FastingDays(
      plan: const FastingPlan(),
      hijriOf: _hijri,
      answer: (day: eid, fasting: true),
    );
    expect(days.isFasted(eid), isFalse);
  });
}
