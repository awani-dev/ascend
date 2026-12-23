import 'package:ascend/features/moon/domain/moon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Published instants, in UTC. Several are eclipses, known to the minute.
  final known = [
    (MoonPhase.full, DateTime.utc(2000, 1, 21, 4, 40)),
    (MoonPhase.newMoon, DateTime.utc(2024, 4, 8, 18, 21)),
    (MoonPhase.full, DateTime.utc(2025, 3, 14, 6, 55)),
    (MoonPhase.full, DateTime.utc(2025, 9, 7, 18, 9)),
    (MoonPhase.full, DateTime.utc(2026, 3, 3, 11, 38)),
    (MoonPhase.newMoon, DateTime.utc(2026, 8, 12, 17, 37)),
    // Meeus, example 49.b.
    (MoonPhase.lastQuarter, DateTime.utc(2044, 1, 21, 23, 47)),
  ];

  test('phases fall at their published instants', () {
    for (final (phase, at) in known) {
      final found = Moon.next(at.subtract(const Duration(days: 2)), count: 1);
      expect(found.single.phase, phase, reason: '$at');
      expect(
        found.single.at.difference(at).inMinutes.abs(),
        lessThanOrEqualTo(4),
        reason: '$at gave ${found.single.at}',
      );
    }
  });

  test('light agrees with the worked example and with the phases', () {
    // Meeus, example 48.a: 1992 April 12, 0h, 67.86% lit and growing.
    final light = Moon.lightAt(DateTime.utc(1992, 4, 12));
    expect(light.lit, closeTo(0.6786, 0.01));
    expect(light.cycle, lessThan(0.5));

    for (final (:phase, :at) in Moon.next(DateTime.utc(2026), count: 60)) {
      final (:cycle, :lit) = Moon.lightAt(at);
      final turn = (cycle - phase.index / 8 + 0.5) % 1 - 0.5;
      expect(turn.abs(), lessThan(0.005), reason: '$phase $at');
      expect(
        lit,
        closeTo(switch (phase) {
          MoonPhase.newMoon => 0,
          MoonPhase.full => 1,
          _ => 0.5,
        }, 0.015),
      );
    }
  });

  test('phases follow one another without gaps for a century', () {
    final all = Moon.next(DateTime.utc(2000), count: 4 * 12 * 100);
    for (var i = 1; i < all.length; i++) {
      expect(all[i].phase.index, (all[i - 1].phase.index + 2) % 8);
      final gap = all[i].at.difference(all[i - 1].at).inHours / 24;
      expect(gap, inInclusiveRange(6.3, 8.5));
    }
  });

  test('a day is named after the phase that happens in it', () {
    MoonPhase on(int month, int day) => Moon.phaseBetween(
      DateTime.utc(2026, month, day),
      DateTime.utc(2026, month, day + 1),
    );
    expect(on(3, 2), MoonPhase.waxingGibbous);
    expect(on(3, 3), MoonPhase.full);
    expect(on(3, 4), MoonPhase.waningGibbous);
    expect(on(8, 11), MoonPhase.waningCrescent);
    expect(on(8, 12), MoonPhase.newMoon);
    expect(on(8, 13), MoonPhase.waxingCrescent);
  });
}
