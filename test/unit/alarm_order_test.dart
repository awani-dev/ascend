import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_order.dart';
import 'package:flutter_test/flutter_test.dart';

PrayerAlarm _alarm(int added, String label, {bool enabled = true}) =>
    PrayerAlarm(
      id: AlarmId(added.toRadixString(36)),
      label: label,
      enabled: enabled,
    );

void main() {
  // Added in this order. The names say when each rings.
  final night = _alarm(1, 'b, tomorrow 02:00');
  final noon = _alarm(2, 'C, today 12:00');
  final off = _alarm(3, 'a, off, tomorrow 06:00', enabled: false);
  final never = _alarm(4, 'd, never');
  final rings = {
    night: DateTime.utc(2026, 3, 11, 2),
    noon: DateTime.utc(2026, 3, 10, 12),
    off: DateTime.utc(2026, 3, 11, 6),
  };
  List<PrayerAlarm> sort(AlarmSort by, {bool descending = false}) =>
      AlarmOrder(by: by, descending: descending).sort(
        // As the table gives them after a deletion was undone.
        [noon, never, off, night],
        nextRing: (alarm) => rings[alarm],
        wallClock: (at) => at,
        name: (alarm) => alarm.label,
      );

  test('next to ring, with those that will not ring at the end', () {
    expect(sort(AlarmSort.nextRing), [noon, night, off, never]);
    expect(sort(AlarmSort.nextRing, descending: true), [
      night,
      noon,
      off,
      never,
    ]);
  });

  test('time of day ignores the date and whether an alarm is on', () {
    expect(sort(AlarmSort.timeOfDay), [night, off, noon, never]);
    expect(sort(AlarmSort.timeOfDay, descending: true), [
      noon,
      off,
      night,
      never,
    ]);
  });

  test('name ignores capital letters', () {
    expect(sort(AlarmSort.name), [off, night, noon, never]);
    expect(sort(AlarmSort.name, descending: true), [never, noon, night, off]);
  });

  test('date added comes from the alarm itself', () {
    expect(sort(AlarmSort.added), [night, noon, off, never]);
    expect(sort(AlarmSort.added, descending: true), [never, off, noon, night]);
  });

  test('the choice is kept', () {
    const order = AlarmOrder(by: AlarmSort.timeOfDay, descending: true);
    final again = AlarmOrder.fromJson(order.toJson());
    expect(again.by, order.by);
    expect(again.descending, isTrue);
  });
}
