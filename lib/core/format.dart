import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/moon/domain/moon.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:intl/intl.dart';

/// Formats values according to the user's language, clock and numerals.
final class Formatter {
  const new(
    this.l10n,
    this.display,
    this._zones, {
    required this.phoneUses24Hours,
    this.hasJumuah = true,
  });

  final AppLocalizations l10n;
  final DisplaySettings display;

  /// How the phone writes times, for whoever left the choice to it.
  final bool phoneUses24Hours;

  /// Whether Dhuhr is called Jumu'ah on Fridays.
  final bool hasJumuah;
  final ZoneService _zones;

  String get _locale => display.language.code;

  bool get uses24Hours => switch (display.clock) {
    ClockFormat.system => phoneUses24Hours,
    ClockFormat.twelveHours => false,
    ClockFormat.twentyFourHours => true,
  };

  static const _arabicZero = 0x0660;

  /// The zeros of the numerals that dates come with in some languages:
  /// Western, Arabic, Persian, Devanagari and Bengali.
  static const _zeros = [0x30, _arabicZero, 0x06F0, 0x0966, 0x09E6];

  /// Writes every digit in [text] with the chosen numerals.
  String digits(Object text) {
    final buffer = StringBuffer();
    for (final unit in '$text'.runes) {
      final zero = _zeros.where((z) => unit >= z && unit <= z + 9).firstOrNull;
      buffer.writeCharCode(
        zero == null
            ? unit
            : (display.arabicDigits ? _arabicZero : 0x30) + unit - zero,
      );
    }
    return buffer.toString();
  }

  String time(DateTime instant, String zoneId) {
    final wall = _zones.wallClock(instant, zoneId);
    return minuteOfDay(.of(wall));
  }

  String minuteOfDay(MinuteOfDay value) {
    final minute = value.minute.toString().padLeft(2, '0');
    if (uses24Hours) {
      return digits('${value.hour.toString().padLeft(2, '0')}:$minute');
    }
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final period = value.hour < 12 ? l10n.am : l10n.pm;
    final time = digits('$hour:$minute $period');
    // Urdu writes AM and PM in Latin letters, which would trade places with the
    // number. Marked as one piece from left to right, they stay together.
    return display.language == AppLanguage.urdu ? '\u2066$time\u2069' : time;
  }

  /// `1:23:45`, or `23:45` under an hour.
  String countdown(Duration remaining) {
    final total = remaining.isNegative ? Duration.zero : remaining;
    String two(int n) => n.toString().padLeft(2, '0');
    final minutes = two(total.inMinutes % 60);
    final seconds = two(total.inSeconds % 60);
    return digits(
      total.inHours > 0
          ? '${total.inHours}:$minutes:$seconds'
          : '$minutes:$seconds',
    );
  }

  /// `1:23:45`, or `23 min` under an hour, where `23:45` would look like a time
  /// of day. Started minutes count, so it never says 0 too early.
  String untilNext(Duration remaining) => remaining.inHours > 0
      ? countdown(remaining)
      : shortDuration(remaining.startedMinutes.clamp(0, 60));

  /// Spoken form of a countdown, to the minute.
  String spokenDuration(Duration remaining) {
    final minutes = remaining.isNegative ? 0 : remaining.inMinutes;
    return [
      if (minutes >= 60) l10n.hours(minutes ~/ 60),
      if (minutes % 60 > 0 || minutes < 60) l10n.minutes(minutes % 60),
    ].join(' ');
  }

  /// `2 days 5 hours`, or `5 hours 20 minutes` within a day.
  String timeLeft(int minutes) {
    final hours = minutes ~/ 60;
    final parts = hours >= 24
        ? [l10n.days(hours ~/ 24), if (hours % 24 > 0) l10n.hours(hours % 24)]
        : [
            if (hours > 0) l10n.hours(hours),
            if (minutes % 60 > 0) l10n.minutes(minutes % 60),
          ];
    return digits(
      parts.join(display.language == AppLanguage.arabic ? ' و' : ' '),
    );
  }

  /// `+2`, `0` or `-2`: how far something is moved.
  String shift(int count) => digits('${count > 0 ? '+' : ''}$count');

  /// `6 h 20 min`, for places with little room.
  String shortDuration(int minutes) => digits(
    [
      if (minutes >= 60) l10n.hoursShort(minutes ~/ 60),
      if (minutes % 60 > 0 || minutes < 60) l10n.minutesShort(minutes % 60),
    ].join(' '),
  );

  /// `5 h 4 min 5 s`
  String shortCountdown(Duration remaining) {
    final left = remaining.isNegative ? Duration.zero : remaining;
    return digits(
      [
        if (left.inHours > 0) l10n.hoursShort(left.inHours),
        if (left.inMinutes > 0) l10n.minutesShort(left.inMinutes % 60),
        l10n.secondsShort(left.inSeconds % 60),
      ].join(' '),
    );
  }

  /// `45 minutes`, or `1 hour 30 minutes`: nobody counts 90 minutes.
  String minutes(int count) =>
      count < 60 ? digits(l10n.minutes(count)) : timeLeft(count);

  String fullDate(CivilDate date) =>
      digits(DateFormat.yMMMMEEEEd(_locale).format(date.asUtcMidnight));

  String shortDate(CivilDate date) =>
      digits(DateFormat.MMMEd(_locale).format(date.asUtcMidnight));

  /// `Next fast: Today`
  String nextFast(CivilDate? next, CivilDate today) => next == null
      ? l10n.fastNone
      : l10n.fastNext(next == today ? l10n.today : shortDate(next));

  String month(CivilDate date) =>
      digits(DateFormat.yMMMM(_locale).format(date.asUtcMidnight));

  /// The name of a Gregorian month by itself.
  String monthName(int month) =>
      DateFormat.LLLL(_locale).format(CivilDate(2024, month, 1).asUtcMidnight);

  /// Two or three letter weekday name. 1 = Monday.
  String weekdayShort(int weekday) =>
      DateFormat.E(_locale).format(CivilDate(2024, 1, weekday).asUtcMidnight);

  /// One letter, where larger text has no room for more.
  String weekdayNarrow(int weekday) => DateFormat(
    'ccccc',
    _locale,
  ).format(CivilDate(2024, 1, weekday).asUtcMidnight);

  String weekdayLong(int weekday) =>
      DateFormat.EEEE(_locale)
          .format(CivilDate(2024, 1, weekday).asUtcMidnight);

  String hijri(HijriDate date) =>
      digits(l10n.hijriDate(date.day, hijriMonth(date.month), date.year));

  String hijriMonthYear(HijriDate date) =>
      digits('${hijriMonth(date.month)} ${date.year}');

  String hijriMonth(int month) => switch (month) {
    1 => l10n.hijriMonth1,
    2 => l10n.hijriMonth2,
    3 => l10n.hijriMonth3,
    4 => l10n.hijriMonth4,
    5 => l10n.hijriMonth5,
    6 => l10n.hijriMonth6,
    7 => l10n.hijriMonth7,
    8 => l10n.hijriMonth8,
    9 => l10n.hijriMonth9,
    10 => l10n.hijriMonth10,
    11 => l10n.hijriMonth11,
    _ => l10n.hijriMonth12,
  };

  String method(PrayerMethod method) => method == PrayerMethod.custom
      ? l10n.ownAngles
      : method.nameFor(display.language.code);

  /// The name of [prayer], or its own name on [weekday] if that is known.
  String prayer(Prayer prayer, {int? weekday}) => switch (prayer) {
    _ when hasJumuah && weekday != null && prayer.isJumuahOn(weekday) =>
      l10n.jumuah,
    Prayer.fajr => l10n.fajr,
    Prayer.sunrise => l10n.sunrise,
    Prayer.dhuhr => l10n.dhuhr,
    Prayer.asr => l10n.asr,
    Prayer.maghrib => l10n.maghrib,
    Prayer.isha => l10n.isha,
  };

  String anchor(AlarmAnchor anchor, {int? weekday}) => switch (anchor) {
    PrayerAnchor(prayer: final p) => prayer(p, weekday: weekday),
    MidnightAnchor() => l10n.midnight,
    LastThirdAnchor() => l10n.lastThird,
    DuhaAnchor() => l10n.duha,
    ClockAnchor() => l10n.clockTime,
  };

  String extra(ExtraTime time) => switch (time) {
    ExtraTime.sunrise => l10n.sunrise,
    ExtraTime.duha => l10n.duha,
    ExtraTime.midnight => l10n.midnight,
    ExtraTime.lastThird => l10n.lastThird,
  };

  String alarmRule(Alarm alarm) => alarm.dayTimes.isEmpty
      ? _rule(alarm.anchor, alarm.baseTime, switch (alarm.repeat) {
          WeeklyRepeat(:final weekdays) => weekdays.singleOrNull,
          _ => null,
        })
      : '${anchor(alarm.anchor)} · ${l10n.differentTimes}';

  /// The rule in effect on one [weekday].
  String alarmRuleOn(Alarm alarm, int weekday) =>
      _rule(alarm.anchor, alarm.timeOn(weekday), weekday);

  String _rule(AlarmAnchor from, int time, int? weekday) {
    if (from is ClockAnchor) return minuteOfDay(MinuteOfDay(time));
    final name = anchor(from, weekday: weekday);
    return switch (time) {
      // The other moments of the day are names in themselves.
      0 => from is PrayerAnchor ? l10n.atTimeOf(name) : name,
      < 0 => l10n.beforeTime(minutes(-time), name),
      _ => l10n.afterTime(minutes(time), name),
    };
  }

  /// `Mon · Thu`, starting from the first day of the week.
  String weekdays(Set<int> days) => [
    for (final day in display.weekdays)
      if (days.contains(day)) weekdayShort(day),
  ].join(' · ');

  /// `1, 3, 13–15`: three or more in a row become a span.
  String dayNumbers(Set<int> days) {
    final spans = <(int, int)>[];
    for (final day in days.toList()..sort()) {
      if (spans.lastOrNull case (final first, final last)
          when last == day - 1) {
        spans.last = (first, day);
      } else {
        spans.add((day, day));
      }
    }
    return digits(
      [
        for (final (first, last) in spans)
          if (last - first >= 2)
            '$first–$last'
          else
            for (var day = first; day <= last; day++) '$day',
      ].join(listSeparator),
    );
  }

  /// Days of a Hijri month every year, by name where they have one.
  String _hijriDaysOf(int month, Set<int> days) {
    final name = hijriMonth(month);
    bool isAll(Set<int> range) =>
        days.length == range.length && days.containsAll(range);
    if (days.length == 30) return name;
    if (isAll(YearlyRepeat.firstTenDays)) {
      return digits(l10n.firstTenDaysOf(name));
    }
    if (isAll(YearlyRepeat.lastTenDays)) {
      return digits(l10n.lastTenDaysOf(name));
    }
    return '${l10n.repeatYearly} · ${l10n.hijriDays(dayNumbers(days), name)}';
  }

  String repeat(AlarmRepeat repeat) {
    return switch (repeat) {
      OnceRepeat() => l10n.once,
      WeeklyRepeat(:final weekdays, :final every) => [
        if (every > 1) digits(l10n.everyNWeeks(every)),
        if (weekdays.length == 7) l10n.everyDay else this.weekdays(weekdays),
      ].join(': '),
      IntervalRepeat(:final every) => digits(l10n.everyNDays(every)),
      MonthlyRepeat(:final days, isHijri: false) => l10n.monthlyOn(
        dayNumbers(days),
      ),
      MonthlyRepeat(:final days) => l10n.hijriMonthlyOn(dayNumbers(days)),
      YearlyRepeat(:final month, :final days, isHijri: true) => _hijriDaysOf(
        month,
        days,
      ),
      YearlyRepeat(:final month, :final days) => [
        l10n.repeatYearly,
        digits(
          [
            for (final day in days.toList()..sort())
              // A leap year has every day.
              DateFormat.MMMd(_locale)
                  .format(CivilDate(2024, month, day).asUtcMidnight),
          ].join(listSeparator),
        ),
      ].join(' · '),
      DatesRepeat(:final dates) =>
        dates.length <= 2
            ? (dates.toList()..sort()).map(shortDate).join(' · ')
            : digits(l10n.datesChosen(dates.length)),
    };
  }

  /// "Al-Mulk 1–5", or only the name for the whole surah.
  String ayahs(Surah surah, int first, int last) {
    final name = display.language.isRightToLeft
        ? surah.nameArabic
        : surah.nameLatin;
    if (first == 1 && last == surah.ayahCount) return name;
    return digits(first == last ? '$name $first' : '$name $first–$last');
  }

  /// The places of [due] in one line. Null when there are too many of them.
  String? places(HifzDue due) => due.places.length > 2
      ? null
      : [
          for (final (:surah, :first, :last) in due.places)
            ayahs(surah, first, last),
        ].join(listSeparator);

  /// Rounded up, as a session that ends early is no disappointment.
  String aboutMinutes(Duration time) =>
      digits(l10n.aboutMinutes(time.startedMinutes));

  /// Some scripts have a comma of their own.
  String get listSeparator => switch (display.language) {
    AppLanguage.arabic || AppLanguage.urdu => '، ',
    AppLanguage.chinese => '、',
    _ => ', ',
  };

  /// Rounded up, so it never promises too much.
  String distance(double meters) => digits(
    meters <= 100
        ? l10n.metersShort('${(meters / 5).ceil() * 5}')
        : meters < 950
        ? l10n.metersShort('${(meters / 50).ceil() * 50}')
        : l10n.kilometersShort('${(meters / 1000).ceil()}'),
  );

  /// [share] of a whole, from 0 to 1.
  String percent(double share) => digits('${(share * 100).round()}%');

  String moonPhase(MoonPhase phase) => switch (phase) {
    MoonPhase.newMoon => l10n.moonNew,
    MoonPhase.waxingCrescent => l10n.moonWaxingCrescent,
    MoonPhase.firstQuarter => l10n.moonFirstQuarter,
    MoonPhase.waxingGibbous => l10n.moonWaxingGibbous,
    MoonPhase.full => l10n.moonFull,
    MoonPhase.waningGibbous => l10n.moonWaningGibbous,
    MoonPhase.lastQuarter => l10n.moonLastQuarter,
    MoonPhase.waningCrescent => l10n.moonWaningCrescent,
  };

  String event(IslamicEvent event) => switch (event) {
    IslamicEvent.newYear => l10n.eventNewYear,
    IslamicEvent.ashura => l10n.eventAshura,
    IslamicEvent.ramadanStart => l10n.eventRamadan,
    IslamicEvent.arafah => l10n.eventArafah,
    IslamicEvent.eidAlFitr => l10n.eventEidFitr,
    IslamicEvent.eidAlAdha => l10n.eventEidAdha,
    IslamicEvent.whiteDay => l10n.eventWhiteDay,
  };
}
