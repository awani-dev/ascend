import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';

/// One prayer at one instant (UTC).
typedef PrayerInstant = ({Prayer prayer, DateTime at, CivilDate day});

typedef DuhaWindow = ({DateTime start, DateTime end});

/// The three times in which prayer is forbidden (Muslim 831), and the two that
/// begin once Fajr and Asr are prayed (al-Bukhari 586).
enum ForbiddenTime {
  /// From the Fajr prayer until sunrise. The app only knows when its time
  /// begins, so whoever has not prayed yet is not meant.
  afterFajr,

  /// From sunrise until the sun is a spear's length up.
  sunrise,

  /// While the sun stands at its highest.
  noon,

  /// From the Asr prayer until the sun sinks. As with Fajr, only the beginning
  /// of its time is known.
  afterAsr,

  /// From the sun being a spear's length above the horizon until it has set.
  sunset;

  /// The prayer that this time comes after, if it begins with one.
  Prayer? get after => switch (this) {
    afterFajr => Prayer.fajr,
    afterAsr => Prayer.asr,
    sunrise || noon || sunset => null,
  };
}

typedef ForbiddenWindow = ({ForbiddenTime time, DateTime start, DateTime end});

extension ForbiddenWindowAt on ForbiddenWindow {
  bool contains(DateTime at) => !at.isBefore(start) && at.isBefore(end);
}

/// All computed instants (UTC) for one civil day at one place.
final class PrayerDay {
  const new({
    required this.date,
    required this.times,
    required this.midnight,
    required this.lastThird,
    this.duha,
    this.forbidden = const [],
  });

  final CivilDate date;
  final Map<Prayer, DateTime> times;

  /// Middle of the night that begins at this day's Maghrib.
  final DateTime midnight;

  /// Start of the last third of the night that begins at this day's Maghrib.
  final DateTime lastThird;

  /// When Duha may be prayed, or null where the day is too short for it.
  final DuhaWindow? duha;

  /// In the order of the day. Empty where the sun does not allow to tell.
  final List<ForbiddenWindow> forbidden;

  DateTime operator [](Prayer prayer) => times[prayer]!;

  DateTime? extra(ExtraTime time) => switch (time) {
    ExtraTime.sunrise => this[Prayer.sunrise],
    ExtraTime.duha => duha?.start,
    ExtraTime.midnight => midnight,
    ExtraTime.lastThird => lastThird,
  };

  /// The forbidden time that is passing at [instant], if any.
  ForbiddenWindow? forbiddenAt(DateTime instant) =>
      forbidden.where((time) => time.contains(instant)).firstOrNull;

  /// When voluntary prayers are allowed again. After Fajr and Asr one
  /// forbidden time goes over into the next. Null if none passes at [instant].
  DateTime? forbiddenUntil(DateTime instant) {
    DateTime? until;
    for (final window in forbidden) {
      if (window.contains(until ?? instant)) until = window.end;
    }
    return until;
  }

  Iterable<PrayerInstant> get instants =>
      Prayer.values.map((p) => (prayer: p, at: this[p], day: date));
}

/// Swappable prayer-time engine. Must compute locally.
abstract interface class PrayerTimesCalculator {
  /// [noon] is 12:00 on the clocks there. It tells which day [date] is near the
  /// date line.
  Result<PrayerDay> compute({
    required CivilDate date,
    required DateTime noon,
    required GeoPoint point,
    required CalculationSettings settings,
  });
}

/// Computes and memoises days for one place and one set of parameters.
final class PrayerSchedule {
  new({
    required this._calculator,
    required this.place,
    required this.settings,
    required this._zones,
  });

  final PrayerTimesCalculator _calculator;
  final ZoneService _zones;
  final Place place;
  final CalculationSettings settings;
  final Map<CivilDate, Result<PrayerDay>> _cache = {};

  Result<PrayerDay> day(CivilDate date) => _cache.putIfAbsent(
    date,
    () => _calculator.compute(
      date: date,
      noon: instantAt(date, const MinuteOfDay(12 * 60)),
      point: place.point,
      settings: settings,
    ),
  );

  CivilDate dateAt(DateTime instant) => _zones.dateAt(instant, place.zoneId);

  /// When clocks at this place show [minute] on [date].
  DateTime instantAt(CivilDate date, MinuteOfDay minute) =>
      _zones.instantAt(date, minute, place.zoneId);

  /// Computable days from [first], skipping any the engine cannot resolve.
  Iterable<PrayerDay> days(CivilDate first, int count) sync* {
    for (var i = 0; i < count; i++) {
      if (day(first.addDays(i)) case Ok(:final value)) yield value;
    }
  }
}

/// Where an instant falls in the prayer timeline.
typedef PrayerPosition = ({PrayerInstant? current, PrayerInstant next});

/// Finds the current and next prayer, including across midnight.
final class PrayerPositionFinder {
  const new();

  Result<PrayerPosition> find(PrayerSchedule schedule, DateTime now) {
    final today = schedule.dateAt(now);
    final timeline =
        schedule
            .days(today.addDays(-1), 4)
            .expand((day) => day.instants)
            .toList()
          ..sort((a, b) => a.at.compareTo(b.at));
    PrayerInstant? current;
    for (final item in timeline) {
      if (item.at.isAfter(now)) return Ok((current: current, next: item));
      current = item;
    }
    return const Err(PrayerTimesUnavailable());
  }
}
