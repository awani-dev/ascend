import 'package:ascend/features/alarms/domain/alarm.dart';

enum AlarmSort { nextRing, timeOfDay, name, added }

/// How the list of alarms is sorted.
final class AlarmOrder {
  const new({this.by = AlarmSort.added, this.descending = false});

  factory fromJson(Map<String, Object?> json) => AlarmOrder(
    by: AlarmSort.values.byName(json['by']! as String),
    descending: json['descending']! as bool,
  );

  final AlarmSort by;
  final bool descending;

  AlarmOrder copyWith({AlarmSort? by, bool? descending}) =>
      AlarmOrder(by: by ?? this.by, descending: descending ?? this.descending);

  Map<String, Object?> toJson() => {'by': by.name, 'descending': descending};

  /// [alarms] in this order. An alarm that is off, or has no next ring, comes
  /// last in both directions, and equal ones keep the order they were added in.
  ///
  /// [nextRing] answers for alarms that are off too, since they keep their
  /// place in the day. [wallClock] is what clocks show at that instant.
  List<PrayerAlarm> sort(
    List<PrayerAlarm> alarms, {
    required DateTime? Function(PrayerAlarm) nextRing,
    required DateTime Function(DateTime) wallClock,
    required String Function(PrayerAlarm) name,
  }) {
    Comparable<Object>? keyOf(PrayerAlarm alarm) => switch (by) {
      AlarmSort.nextRing => alarm.enabled ? nextRing(alarm) : null,
      AlarmSort.timeOfDay => switch (nextRing(alarm)) {
        final at? => _minuteOf(wallClock(at)),
        null => null,
      },
      AlarmSort.name => name(alarm).toLowerCase(),
      AlarmSort.added => addedAt(alarm),
    };

    final keyed = [for (final alarm in alarms) (alarm, keyOf(alarm))]
      ..sort((a, b) {
        final ((first, x), (second, y)) = (a, b);
        if (x == null || y == null) {
          if (x != null) return -1;
          if (y != null) return 1;
        } else {
          final result = x.compareTo(y);
          if (result != 0) return descending ? -result : result;
        }
        return addedAt(first).compareTo(addedAt(second));
      });
    return [for (final (alarm, _) in keyed) alarm];
  }

  static num _minuteOf(DateTime clock) => clock.hour * 60 + clock.minute;

  /// An alarm's id is the moment it was made, so that undoing a deletion also
  /// restores its place.
  static num addedAt(PrayerAlarm alarm) =>
      int.tryParse(alarm.id.value, radix: 36) ?? 0;
}
