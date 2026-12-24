import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('strength', () {
    test('follows the intensity and is off at the lowest step', () {
      const on = HapticSettings(intensity: 35);
      expect(HapticCue.values.map(on.strengthOf), everyElement(35));
      final lowest = on.copyWith(intensity: 0);
      expect(HapticCue.values.map(lowest.strengthOf), everyElement(isNull));
      final off = on.copyWith(enabled: false);
      expect(HapticCue.values.map(off.strengthOf), everyElement(isNull));
    });

    test('milestones only leaves out single counts and changes', () {
      const settings = HapticSettings(milestonesOnly: true);
      expect(settings.strengthOf(HapticCue.count), isNull);
      expect(settings.strengthOf(HapticCue.change), isNull);
      expect(settings.strengthOf(HapticCue.milestone), isNotNull);
      expect(settings.strengthOf(HapticCue.complete), isNotNull);
    });
  });

  test('fast taps are thinned out, but a milestone always plays', () {
    final throttle = HapticThrottle();
    bool at(int ms, [HapticCue cue = HapticCue.count]) =>
        throttle.allows(cue, Duration(milliseconds: ms));
    expect(at(0), isTrue);
    expect(at(20), isFalse);
    expect(at(50), isTrue);
    expect(at(60, HapticCue.complete), isTrue);
    // The next count would cut the pattern short.
    expect(at(200), isFalse);
    expect(at(290), isTrue);
  });

  group('what a count finishes', () {
    Tasbeeh item(String id) => tasbeehList.firstWhere((t) => t.id == id);
    HapticCue cue(String id, int count, {int? goal}) =>
        TasbeehCounts(day: CivilDate(2026, 3, 10))
            .withGoal(item(id), goal)
            .withCount(item(id), count)
            .cueAfter(item(id));

    test('each phrase after prayer, then the round', () {
      expect(cue('afterPrayer', 0), HapticCue.count);
      expect(cue('afterPrayer', 32), HapticCue.milestone);
      expect(cue('afterPrayer', 65), HapticCue.milestone);
      expect(cue('afterPrayer', 98), HapticCue.milestone);
      expect(cue('afterPrayer', 99), HapticCue.complete);
      expect(cue('afterPrayer', 100), HapticCue.count);
    });

    test('a hundred, a goal of your own, or no end', () {
      expect(cue('subhanAllah', 98), HapticCue.count);
      expect(cue('subhanAllah', 99), HapticCue.complete);
      expect(cue('hawqala', 24, goal: 25), HapticCue.complete);
      expect(cue('hawqala', 24), HapticCue.count);
    });
  });

  test('switching keeps each count and remembers the last one used', () {
    final [first, second, ...] = tasbeehList;
    final counts = TasbeehCounts(day: CivilDate(2026, 3, 10))
        .withCount(first, 12)
        .withCount(second, 5)
        .withLast(first);
    expect(counts.current, first);
    expect(counts.of(first), 12);
    expect(counts.of(second), 5);
  });

  test('every dhikr has a name and a spelling of its sound', () {
    for (final item in tasbeehList) {
      expect(item.name != null, item.kind == TasbeehKind.single);
      for (final step in item.steps) {
        expect(step.latin, isNotEmpty);
      }
    }
  });
}
