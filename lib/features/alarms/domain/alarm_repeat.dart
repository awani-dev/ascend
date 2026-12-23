import 'package:ascend/core/time.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';

typedef HijriLookup = HijriDate? Function(CivilDate date);

/// The days on which an alarm rings.
sealed class AlarmRepeat {
  const new();

  factory fromJson(Map<String, Object?> json) {
    Set<int> numbers(String key) => {
      ...(json[key]! as List<Object?>).cast<int>(),
    };
    CivilDate start() => CivilDate.parse(json['start']! as String);
    return switch (json['type']) {
      'weekly' => WeeklyRepeat(
        numbers('weekdays'),
        every: (json['every']! as int).clamp(1, WeeklyRepeat.maxEvery),
        start: json['start'] == null ? null : start(),
      ),
      'interval' => IntervalRepeat(
        (json['every']! as int).clamp(1, IntervalRepeat.maxEvery),
        start(),
      ),
      'monthly' => MonthlyRepeat(
        numbers('days'),
        isHijri: json['hijri']! as bool,
      ),
      'dates' => DatesRepeat({
        for (final date in json['dates']! as List<Object?>)
          CivilDate.parse(date! as String),
      }),
      _ => const OnceRepeat(),
    };
  }

  bool includes(CivilDate date, HijriLookup hijriOf);

  Map<String, Object?> toJson();
}

/// The next time it can ring, then never again.
final class OnceRepeat extends AlarmRepeat {
  const new();

  @override
  bool includes(CivilDate date, HijriLookup hijriOf) => true;

  @override
  Map<String, Object?> toJson() => {'type': 'once'};
}

/// Chosen weekdays, every week or every few weeks.
final class WeeklyRepeat extends AlarmRepeat {
  const new(this.weekdays, {this.every = 1, this.start});

  static const Set<int> allDays = {1, 2, 3, 4, 5, 6, 7};
  static const maxEvery = 12;

  /// ISO weekdays, 1 = Monday.
  final Set<int> weekdays;
  final int every;

  /// First day of the first week, used when [every] is more than one.
  final CivilDate? start;

  @override
  bool includes(CivilDate date, HijriLookup hijriOf) {
    if (!weekdays.contains(date.weekday)) return false;
    final start = this.start;
    if (every == 1 || start == null) return true;
    final days = date.differenceInDays(start);
    return days >= 0 && (days ~/ 7) % every == 0;
  }

  @override
  Map<String, Object?> toJson() => {
    'type': 'weekly',
    'weekdays': weekdays.toList()..sort(),
    'every': every,
    'start': start?.toString(),
  };
}

/// Every few days, counted from [start].
final class IntervalRepeat extends AlarmRepeat {
  const new(this.every, this.start);

  static const maxEvery = 90;

  final int every;
  final CivilDate start;

  @override
  bool includes(CivilDate date, HijriLookup hijriOf) {
    final days = date.differenceInDays(start);
    return days >= 0 && days % every == 0;
  }

  @override
  Map<String, Object?> toJson() => {
    'type': 'interval',
    'every': every,
    'start': '$start',
  };
}

/// Chosen days of each month, Gregorian or Hijri.
final class MonthlyRepeat extends AlarmRepeat {
  const new(this.days, {required this.isHijri});

  final Set<int> days;
  final bool isHijri;

  @override
  bool includes(CivilDate date, HijriLookup hijriOf) =>
      days.contains(isHijri ? hijriOf(date)?.day : date.day);

  @override
  Map<String, Object?> toJson() => {
    'type': 'monthly',
    'days': days.toList()..sort(),
    'hijri': isHijri,
  };
}

/// Exactly the chosen dates.
final class DatesRepeat extends AlarmRepeat {
  const new(this.dates);
  final Set<CivilDate> dates;

  @override
  bool includes(CivilDate date, HijriLookup hijriOf) => dates.contains(date);

  @override
  Map<String, Object?> toJson() => {
    'type': 'dates',
    'dates': [for (final date in dates.toList()..sort()) '$date'],
  };
}
