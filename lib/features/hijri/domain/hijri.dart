import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';

final class HijriDate {
  const new(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  bool get isRamadan => month == 9;

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day AH';
}

/// Finds the Hijri date of a day. Null where the calendar has none.
typedef HijriLookup = HijriDate? Function(CivilDate date);

enum HijriSystem { ummAlQura, tabular }

final class HijriSettings {
  const new({this.system = HijriSystem.ummAlQura, this.dayAdjustment = 0});

  factory fromJson(Map<String, Object?> json) => HijriSettings(
    system: HijriSystem.values.byName(json['system']! as String),
    dayAdjustment: (json['adjustment']! as int).clamp(
      -maxAdjustment,
      maxAdjustment,
    ),
  );

  static const maxAdjustment = 2;

  final HijriSystem system;

  /// Moon-sighting correction, from -2 to +2 days.
  final int dayAdjustment;

  HijriSettings copyWith({HijriSystem? system, int? dayAdjustment}) =>
      HijriSettings(
        system: system ?? this.system,
        dayAdjustment: dayAdjustment ?? this.dayAdjustment,
      );

  Map<String, Object?> toJson() => {
    'system': system.name,
    'adjustment': dayAdjustment,
  };
}

abstract interface class HijriCalendarService {
  Result<HijriDate> fromCivil(CivilDate date);
}

/// Arithmetic Islamic calendar (30-year cycle, civil epoch). Any year from 1.
final class TabularHijriCalendar implements HijriCalendarService {
  const new();

  static final CivilDate _unixEpoch = CivilDate(1970, 1, 1);
  static const int _julianDayOfUnixEpoch = 2440588;
  static const int _islamicEpoch = 1948440;

  int _firstOfMonth(int year, int month) =>
      (29.5 * (month - 1)).ceil() +
      (year - 1) * 354 +
      (3 + 11 * year) ~/ 30 +
      _islamicEpoch;

  @override
  Result<HijriDate> fromCivil(CivilDate date) {
    final julianDay = date.differenceInDays(_unixEpoch) + _julianDayOfUnixEpoch;
    if (julianDay < _islamicEpoch) return const Err(HijriDateOutOfRange());
    final year = (30 * (julianDay - _islamicEpoch) + 10646) ~/ 10631;
    var month = 12;
    while (month > 1 && _firstOfMonth(year, month) > julianDay) {
      month--;
    }
    return Ok(
      HijriDate(year, month, julianDay - _firstOfMonth(year, month) + 1),
    );
  }
}

/// Uses [primary] and falls back where its table has no data.
final class FallbackHijriCalendar implements HijriCalendarService {
  const new({required this.primary, required this.fallback});

  final HijriCalendarService primary;
  final HijriCalendarService fallback;

  @override
  Result<HijriDate> fromCivil(CivilDate date) =>
      switch (primary.fromCivil(date)) {
        final Ok<HijriDate> ok => ok,
        Err() => fallback.fromCivil(date),
      };
}

/// The Hijri date in effect at an instant. The Hijri day begins at Maghrib.
final class HijriDateResolver {
  const new(this._calendar);

  final HijriCalendarService _calendar;

  /// Date of the daytime part of [date], with the user's correction.
  Result<HijriDate> forDaytimeOf(CivilDate date, {int adjustment = 0}) =>
      _calendar.fromCivil(date.addDays(adjustment));

  /// [forDaytimeOf] for rules that look at many days.
  HijriLookup lookup(int adjustment) =>
      (date) => forDaytimeOf(date, adjustment: adjustment).valueOrNull;

  Result<HijriDate> dateAt({
    required PrayerSchedule schedule,
    required DateTime now,
    int adjustment = 0,
  }) {
    final civil = schedule.dateAt(now);
    final day = schedule.day(civil).valueOrNull;
    final afterMaghrib = day != null && !now.isBefore(day[Prayer.maghrib]);
    return forDaytimeOf(
      afterMaghrib ? civil.addDays(1) : civil,
      adjustment: adjustment,
    );
  }
}

/// Days that are fasted. Each rests on a narration, which the calendar names.
enum FastDay {
  ramadan,

  /// Six days after Eid al-Fitr. Any will do, and the first are marked.
  shawwal,
  arafah,

  /// With the day before it.
  ashura,

  /// The 13th, 14th and 15th of every month.
  whiteDays;

  static FastDay? on(HijriDate date) => switch ((date.month, date.day)) {
    _ when isForbidden(date) => null,
    (9, _) => ramadan,
    (10, >= 2 && <= 7) => shawwal,
    (12, 9) => arafah,
    (1, 9 || 10) => ashura,
    (_, >= 13 && <= 15) => whiteDays,
    _ => null,
  };

  /// The two Eids and the days of Tashriq, when fasting is not allowed
  /// (al-Bukhari 1990, Muslim 1141).
  static bool isForbidden(HijriDate date) => switch ((date.month, date.day)) {
    (10, 1) || (12, >= 10 && <= 13) => true,
    _ => false,
  };
}

enum IslamicEvent {
  newYear,
  ashura,
  ramadanStart,
  arafah,
  eidAlFitr,
  eidAlAdha;

  static IslamicEvent? on(HijriDate date) => switch ((date.month, date.day)) {
    (1, 1) => newYear,
    (1, 10) => ashura,
    (9, 1) => ramadanStart,
    (10, 1) => eidAlFitr,
    (12, 9) => arafah,
    (12, 10) => eidAlAdha,
    _ => null,
  };

  /// The next occurrence of each yearly event, soonest first, from [from] on.
  static List<UpcomingEvent> upcoming(CivilDate from, HijriLookup hijriOf) {
    final found = <IslamicEvent, UpcomingEvent>{};
    // A Hijri year has at most 355 days, so every event falls within one.
    var step = 1;
    for (var i = 0; i <= 355 && found.length < values.length; i += step) {
      final date = from.addDays(i);
      final hijri = hijriOf(date);
      // Yearly events fall on the 1st, 9th or 10th, so skip the days between.
      step = switch (hijri?.day) {
        final day? when day < 9 => 9 - day,
        final day? when day >= 10 && day < 29 => 29 - day,
        _ => 1,
      };
      final event = hijri == null ? null : on(hijri);
      if (event == null) continue;
      found.putIfAbsent(
        event,
        () => (event: event, date: date, hijri: hijri!, daysAway: i),
      );
    }
    return found.values.toList();
  }
}

typedef UpcomingEvent = ({
  IslamicEvent event,
  CivilDate date,
  HijriDate hijri,
  int daysAway,
});

/// Days shown together as one month, in either calendar.
final class MonthSpan {
  const new(this.first, this.length);

  /// The Gregorian month that holds [date].
  factory gregorian(CivilDate date) {
    final first = CivilDate(date.year, date.month, 1);
    final next = CivilDate(date.year, date.month + 1, 1);
    return MonthSpan(first, next.differenceInDays(first));
  }

  /// The Hijri month that holds [date], or null outside the calendar's range.
  static MonthSpan? hijri(CivilDate date, HijriLookup hijriOf) {
    final at = hijriOf(date);
    if (at == null) return null;
    final first = date.addDays(1 - at.day);
    // A month has 29 or 30 days.
    final length = hijriOf(first.addDays(29))?.day == 1 ? 29 : 30;
    return MonthSpan(first, length);
  }

  final CivilDate first;
  final int length;

  CivilDate get last => first.addDays(length - 1);

  bool contains(CivilDate date) {
    final index = date.differenceInDays(first);
    return index >= 0 && index < length;
  }
}
