import 'dart:math';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

final _day = CivilDate(2026, 12, 25);

/// The last days, today at the end. `x` is done, `.` is missed.
ZadDays _days(String days, {List<ZadPause> pauses = const []}) => ZadDays(
  steps: {
    for (final (i, char) in days.split('').indexed)
      if (char == 'x') _day.addDays(i - days.length + 1): {ZadStep.review},
  },
  pauses: pauses,
);

int _streak(String days, {List<ZadPause> pauses = const []}) =>
    _days(days, pauses: pauses).streak(_day);

void main() {
  test('days in a row are counted, and an open day breaks nothing', () {
    expect(_streak(''), 0);
    expect(_streak('x'), 1);
    expect(_streak('xxx'), 3);
    expect(_streak('xxx.'), 3);
  });

  test('one missed day in seven is forgiven, and adds nothing', () {
    expect(_streak('xxx.xxx'), 6);
    expect(_streak('xxx..'), 3);
    expect(_streak('xxx...'), 0);
    expect(_streak('xxx..x'), 1);
    expect(_streak('xx.xxxxxx.x'), 9);
    expect(_streak('xx.xxxxx.x'), 6);
  });

  test('a pause holds the row for as long as it lasts', () {
    ZadPause pause(int from, int? to) => ZadPause(
      first: _day.addDays(from),
      last: to == null ? null : _day.addDays(to),
    );
    expect(_streak('xxx.........', pauses: [pause(-8, null)]), 3);
    expect(_streak('xxx........x', pauses: [pause(-8, -1)]), 4);
    // One rest day fits beside it, two do not.
    expect(_streak('xxx........x', pauses: [pause(-7, -1)]), 4);
    expect(_streak('xxx........x', pauses: [pause(-6, -1)]), 1);
    // What is done all the same counts.
    expect(_streak('xxx..x.....x', pauses: [pause(-8, -1)]), 5);
    final days = _days('x', pauses: [pause(-3, 2)]);
    expect(days.isPaused(_day), isTrue);
    expect(days.isPaused(_day.addDays(3)), isFalse);
  });

  test('a row is never shorter than it was before Zad', () {
    final chance = Random(7);
    for (var round = 0; round < 500; round++) {
      final goalDays = {
        for (var i = 0; i < 40; i++)
          if (chance.nextInt(5) > 0) _day.addDays(-i),
      };
      var before = 0;
      var at = goalDays.contains(_day) ? _day : _day.addDays(-1);
      for (; goalDays.contains(at); at = at.addDays(-1)) {
        before++;
      }
      final days = ZadDays(goalDays: goalDays);
      expect(days.streak(_day), greaterThanOrEqualTo(before));
      expect(days.steps.keys.toSet(), goalDays);
    }
  });

  test('goal days count until Zad has a day of reading of its own', () {
    final days = ZadDays(
      goalDays: {_day.addDays(-3), _day.addDays(-2), _day},
      steps: {
        _day.addDays(-3): {ZadStep.review},
        _day.addDays(-1): {ZadStep.read},
      },
    );
    expect(days.on(_day.addDays(-3)), {ZadStep.review, ZadStep.read});
    expect(days.on(_day.addDays(-2)), {ZadStep.read});
    // Read after midnight, it belongs to the evening before.
    expect(days.on(_day), isEmpty);
    expect(days.streak(_day), 3);
  });

  test('the day begins at Fajr, as for the athkar', () {
    final schedule = scheduleIn(
      algiers,
      calculator: const FixedTimesCalculator('Africa/Algiers'),
    );
    CivilDate at(int hour, int minute) => const AthkarWindows().dayAt(
      schedule,
      local('Africa/Algiers', 2026, 12, 26, hour, minute),
    );
    expect(at(0, 30), _day);
    expect(at(4, 59), _day);
    expect(at(5, 0), _day.addDays(1));
  });
}
