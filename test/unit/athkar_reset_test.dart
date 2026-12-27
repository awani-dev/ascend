import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

const _zone = 'Africa/Algiers';

/// Every day here has Fajr at 05:00, Asr at 15:45 and Maghrib at 18:10.
void main() {
  final schedule = scheduleIn(
    algiers,
    calculator: const FixedTimesCalculator(_zone),
  );
  String key(
    String set,
    int day,
    int hour, [
    int minute = 0,
    AthkarSettings settings = const AthkarSettings(),
  ]) => const AthkarWindows().sessionKey(
    set,
    schedule,
    settings,
    local(_zone, 2026, 3, day, hour, minute),
  );

  test('one evening is one session, from before Asr until Fajr', () {
    final evening = key('evening', 10, 16);
    for (final (day, hour, minute) in [
      (10, 15, 30), // early, before Asr
      (10, 18, 9), // the Hijri date changes a minute later
      (10, 18, 10),
      (10, 18, 11),
      (10, 23, 59),
      (11, 0, 0),
      (11, 0, 1),
      (11, 4, 59),
    ]) {
      expect(key('evening', day, hour, minute), evening);
    }
    expect(key('evening', 11, 5), isNot(evening));
  });

  test('a choice to begin the evening at Maghrib changes nothing', () {
    const late = AthkarSettings(eveningStart: EveningStart.maghrib);
    final evening = key('evening', 10, 18, 11, late);
    expect(key('evening', 10, 17, 0, late), evening);
    expect(key('evening', 11, 4, 59, late), evening);
    expect(key('evening', 11, 5, 0, late), isNot(evening));
  });

  test('the morning starts again at Fajr', () {
    final morning = key('morning', 10, 5);
    expect(key('morning', 10, 12), morning);
    expect(key('morning', 10, 18, 11), morning);
    expect(key('morning', 11, 4, 59), morning);
    expect(key('morning', 11, 5), isNot(morning));
  });

  test('days without opening the app each count as a new one', () {
    for (final set in ['morning', 'evening']) {
      final keys = {for (var day = 10; day <= 16; day++) key(set, day, 19)};
      expect(keys, hasLength(7));
    }
  });

  test('after prayer each prayer is a session, and sunrise is not', () {
    String after(int day, int hour, [int minute = 0]) =>
        key(AthkarCategory.afterPrayerId, day, hour, minute);
    // Fajr, Dhuhr, Asr, Maghrib and Isha of one day, then the next Fajr.
    final keys = [
      after(10, 5),
      after(10, 12, 30),
      after(10, 15, 45),
      after(10, 18, 10),
      after(10, 19, 40),
      after(11, 5),
    ];
    expect(keys.toSet(), hasLength(6));
    expect(after(10, 12, 29), keys[0]);
    // Isha lasts through the night, also past midnight.
    expect(after(11, 4, 59), keys[4]);
  });

  test('without the daily reset nothing starts again', () {
    const never = AthkarSettings(dailyReset: false);
    for (final set in ['evening', AthkarCategory.afterPrayerId]) {
      expect(key(set, 10, 19, 0, never), key(set, 16, 12, 45, never));
    }
  });
}
