import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/hijri/data/umm_al_qura_calendar.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';

/// Local astronomical calculation through `adhan_dart`.
final class AdhanDartCalculator implements PrayerTimesCalculator {
  const new();

  @override
  Result<PrayerDay> compute({
    required CivilDate date,
    required DateTime noon,
    required GeoPoint point,
    required CalculationSettings settings,
  }) {
    final times = _timesOn(
      date,
      noon,
      point,
      _parameters(settings, point.latitude, date),
    );
    final tomorrow = date.addDays(1);
    final nextFajr = _timesOn(
      tomorrow,
      noon.add(const Duration(days: 1)),
      point,
      _parameters(settings, point.latitude, tomorrow),
    )[Prayer.fajr]!;
    final maghrib = times[Prayer.maghrib]!;
    if (!_isOrdered([...times.values, nextFajr])) {
      return const Err(PrayerTimesUnavailable());
    }
    final sun = _timesOn(date, noon, point, _sunAlone());
    final duha = _duha(sun, times[Prayer.sunrise]!);
    final night = nextFajr.difference(maghrib);
    return Ok(
      PrayerDay(
        date: date,
        times: times,
        midnight: _toMinute(maghrib.add(night ~/ 2)),
        lastThird: _toMinute(maghrib.add(night * 2 ~/ 3)),
        duha: duha,
        forbidden: _forbidden(sun, times, duha),
      ),
    );
  }

  /// How long the sun takes to rise by a spear's length, and to sink by it.
  static const _spearLength = Duration(minutes: 15);
  static const _nearNoon = Duration(minutes: 10);

  /// The library puts the sun's noon into the UTC day that it is given. Near
  /// the date line that is another day on the calendar there, and it mixes two
  /// days where noon falls on midnight UTC. So it is asked for a point 10
  /// degrees nearer to Greenwich, which the sun passes 40 minutes earlier or
  /// later.
  static Map<Prayer, DateTime> _timesOn(
    CivilDate day,
    DateTime noon,
    GeoPoint point,
    adhan.CalculationParameters parameters,
  ) {
    final aside = switch (point.longitude) {
      > 170 => -10,
      < -170 => 10,
      _ => 0,
    };
    Map<Prayer, DateTime> on(CivilDate day) {
      final times = adhan.PrayerTimes(
        date: day.asUtcMidnight,
        coordinates: adhan.Coordinates(point.latitude, point.longitude + aside),
        calculationParameters: parameters,
      );
      DateTime at(DateTime time) =>
          time.toUtc().add(Duration(minutes: 4 * aside));
      final dhuhr = at(times.dhuhr);
      final maghrib = at(times.maghrib);
      final asr = at(times.asr);
      return {
        Prayer.fajr: at(times.fajr),
        Prayer.sunrise: at(times.sunrise),
        Prayer.dhuhr: dhuhr,
        // On the shortest polar days rounding puts it a minute or two outside.
        Prayer.asr: asr.isBefore(dhuhr)
            ? dhuhr
            : asr.isAfter(maghrib)
            ? maghrib
            : asr,
        Prayer.maghrib: maghrib,
        Prayer.isha: at(times.isha),
      };
    }

    final times = on(day);
    final daysLate = (times[Prayer.dhuhr]!.difference(noon).inHours / 24)
        .round();
    return daysLate == 0 ? times : on(day.addDays(-daysLate));
  }

  /// The sun itself, without any correction.
  static adhan.CalculationParameters _sunAlone() =>
      adhan.CalculationMethodParameters.muslimWorldLeague()
        ..methodAdjustments = {for (final p in adhan.Prayer.values) p: 0}
        ..polarCircleResolution = adhan.PolarCircleResolution.aqrabBalad;

  /// From the sun being a spear's length up, about 15 minutes after it rises,
  /// until shortly before it stands at its highest. Measured from the sun
  /// itself, so corrections to the shown times cannot move it into the times
  /// when prayer is discouraged.
  static DuhaWindow? _duha(Map<Prayer, DateTime> sun, DateTime shownSunrise) {
    final risen = sun[Prayer.sunrise]!.add(_spearLength);
    final start = risen.isBefore(shownSunrise) ? shownSunrise : risen;
    final end = sun[Prayer.dhuhr]!.subtract(_nearNoon);
    return end.isAfter(start) ? (start: start, end: end) : null;
  }

  /// Begins with the sun itself, and ends no earlier than the time shown for
  /// the prayer that follows.
  static List<ForbiddenWindow> _forbidden(
    Map<Prayer, DateTime> sun,
    Map<Prayer, DateTime> shown,
    DuhaWindow? duha,
  ) {
    // On such short days they would run into each other.
    if (duha == null) return const [];
    DateTime later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
    final sunrise = sun[Prayer.sunrise]!;
    final risen = sunrise.isBefore(shown[Prayer.sunrise]!)
        ? sunrise
        : shown[Prayer.sunrise]!;
    final sunset = sun[Prayer.maghrib]!;
    final sinking = sunset.subtract(_spearLength);
    final fajr = shown[Prayer.fajr]!;
    final asr = shown[Prayer.asr]!;
    return [
      if (fajr.isBefore(risen))
        (time: ForbiddenTime.afterFajr, start: fajr, end: risen),
      (time: ForbiddenTime.sunrise, start: risen, end: duha.start),
      (
        time: ForbiddenTime.noon,
        start: duha.end,
        end: later(sun[Prayer.dhuhr]!, shown[Prayer.dhuhr]!),
      ),
      if (asr.isBefore(sinking))
        (time: ForbiddenTime.afterAsr, start: asr, end: sinking),
      (
        time: ForbiddenTime.sunset,
        start: sinking,
        end: later(sunset, shown[Prayer.maghrib]!),
      ),
    ];
  }

  static DateTime _toMinute(DateTime t) =>
      DateTime.utc(t.year, t.month, t.day, t.hour, t.minute);

  static bool _isOrdered(List<DateTime> instants) {
    for (var i = 1; i < instants.length; i++) {
      if (instants[i].isBefore(instants[i - 1])) return false;
    }
    return true;
  }

  static adhan.CalculationParameters _parameters(
    CalculationSettings settings,
    double latitude,
    CivilDate date,
  ) {
    final isAutomatic = settings.highLatitude == HighLatitudeMode.automatic;
    final parameters = _base(settings, latitude, date)
      ..madhab = switch (settings.madhab) {
        AsrMadhab.shafi => adhan.Madhab.shafi,
        AsrMadhab.hanafi => adhan.Madhab.hanafi,
      }
      ..highLatitudeRule = switch (settings.highLatitude) {
        HighLatitudeMode.automatic || HighLatitudeMode.middleOfNight =>
          adhan.HighLatitudeRule.middleOfTheNight,
        HighLatitudeMode.seventhOfNight =>
          adhan.HighLatitudeRule.seventhOfTheNight,
        HighLatitudeMode.twilightAngle => adhan.HighLatitudeRule.twilightAngle,
      }
      // Where the sun does not rise or set, use the nearest latitude where it
      // does.
      ..polarCircleResolution = adhan.PolarCircleResolution.aqrabBalad
      ..adjustments = {
        adhan.Prayer.fajr: settings.adjustmentFor(Prayer.fajr),
        adhan.Prayer.sunrise: settings.adjustmentFor(Prayer.sunrise),
        adhan.Prayer.dhuhr: settings.adjustmentFor(Prayer.dhuhr),
        adhan.Prayer.asr: settings.adjustmentFor(Prayer.asr),
        adhan.Prayer.maghrib: settings.adjustmentFor(Prayer.maghrib),
        adhan.Prayer.isha: settings.adjustmentFor(Prayer.isha),
      };
    if (!isAutomatic) return parameters;
    // The one authority whose own table shows its rule: by the angle.
    if (settings.method == PrayerMethod.kazakhstan) {
      return parameters
        ..highLatitudeRule = adhan.HighLatitudeRule.twilightAngle;
    }
    return latitude.abs() > 48 ? _FifthOfTheNight(parameters) : parameters;
  }

  static adhan.CalculationParameters _base(
    CalculationSettings settings,
    double latitude,
    CivilDate date,
  ) => switch (settings.method) {
    PrayerMethod.muslimWorldLeague =>
      adhan.CalculationMethodParameters.muslimWorldLeague(),
    PrayerMethod.egyptian => adhan.CalculationMethodParameters.egyptian(),
    PrayerMethod.ummAlQura =>
      adhan.CalculationMethodParameters.ummAlQura()
        ..ishaInterval = _isRamadan(date) ? 120 : 90,
    PrayerMethod.karachi => adhan.CalculationMethodParameters.karachi(),
    PrayerMethod.northAmerica =>
      adhan.CalculationMethodParameters.northAmerica(),
    PrayerMethod.moonsighting =>
      adhan.CalculationMethodParameters.moonsightingCommittee(),
    // These three differ from the library, by their official timetables:
    // test/fixtures/timetables/official.txt.
    PrayerMethod.algerian =>
      adhan.CalculationMethodParameters.algerian()
        ..rounding = adhan.Rounding.up
        ..methodAdjustments = const {
          adhan.Prayer.sunrise: -1,
          adhan.Prayer.maghrib: 3,
        },
    PrayerMethod.tunisian =>
      adhan.CalculationMethodParameters.tunisia()
        ..methodAdjustments = const {adhan.Prayer.maghrib: 2},
    PrayerMethod.moroccan => adhan.CalculationMethodParameters.morocco(),
    PrayerMethod.france => adhan.CalculationMethodParameters.france(),
    PrayerMethod.portugal => adhan.CalculationMethodParameters.portugal(),
    PrayerMethod.turkiye => adhan.CalculationMethodParameters.turkiye(),
    PrayerMethod.bosnian => _angles(18, 16, {
      adhan.Prayer.sunrise: -6,
      adhan.Prayer.dhuhr: 1,
      adhan.Prayer.maghrib: 6,
    }),
    PrayerMethod.russia => adhan.CalculationMethodParameters.russia(),
    PrayerMethod.kazakhstan => _kazakhstan(latitude),
    PrayerMethod.dubai => _dubai(),
    PrayerMethod.gulf => adhan.CalculationMethodParameters.gulfRegion(),
    PrayerMethod.kuwait => adhan.CalculationMethodParameters.kuwait(),
    PrayerMethod.qatar => adhan.CalculationMethodParameters.qatar(),
    PrayerMethod.jordan => adhan.CalculationMethodParameters.jordan(),
    PrayerMethod.malaysia => _angles(18, 18, {
      adhan.Prayer.fajr: 1,
      adhan.Prayer.sunrise: -1,
      adhan.Prayer.dhuhr: 2,
      adhan.Prayer.asr: 1,
      adhan.Prayer.maghrib: 1,
      adhan.Prayer.isha: 1,
    })..rounding = adhan.Rounding.up,
    PrayerMethod.singapore => adhan.CalculationMethodParameters.singapore(),
    PrayerMethod.indonesian =>
      adhan.CalculationMethodParameters.indonesian()
        ..rounding = adhan.Rounding.up
        ..methodAdjustments = const {
          adhan.Prayer.fajr: 2,
          adhan.Prayer.sunrise: -4,
          adhan.Prayer.dhuhr: 3,
          adhan.Prayer.asr: 2,
          adhan.Prayer.maghrib: 3,
          adhan.Prayer.isha: 2,
        },
    PrayerMethod.tehran => adhan.CalculationMethodParameters.tehran(),
    PrayerMethod.jafari => adhan.CalculationMethodParameters.jafari(),
    PrayerMethod.custom => _angles(settings.fajrAngle, settings.ishaAngle, {
      adhan.Prayer.dhuhr: 1,
    }),
  };

  static adhan.CalculationParameters _angles(
    double fajr,
    double isha,
    Map<adhan.Prayer, int> margins,
  ) => adhan.CalculationParameters(
    method: adhan.CalculationMethod.other,
    fajrAngle: fajr,
    ishaAngle: isha,
    methodAdjustments: margins,
  );

  static adhan.CalculationParameters _kazakhstan(double latitude) {
    final margin = latitude < 48 ? 3 : 5;
    return _angles(15, 15, {
      adhan.Prayer.sunrise: -margin,
      adhan.Prayer.dhuhr: margin,
      adhan.Prayer.asr: margin,
      adhan.Prayer.maghrib: margin,
    });
  }

  /// shortcut: the calendar of Umm al-Qura, without the user's correction of
  /// the Hijri date. Pass that in if it ever matters outside Saudi Arabia.
  static bool _isRamadan(CivilDate date) =>
      hijriCalendarFor(HijriSystem.ummAlQura)
          .fromCivil(date)
          .valueOrNull
          ?.isRamadan ??
      false;

  /// adhan_dart 2.0.2 adds three minutes to Asr. The upstream Adhan library has
  /// since corrected this to one, which matches the official 2026 timetable.
  static adhan.CalculationParameters _dubai() {
    final parameters = adhan.CalculationMethodParameters.dubai();
    return parameters
      ..methodAdjustments = {
        ...parameters.methodAdjustments,
        adhan.Prayer.asr: 1,
      };
  }
}

/// Dawn and dusk take at most a fifth of the night. The library offers a
/// seventh, which cuts off a dawn that can still be seen: in Berlin already in
/// March. A fifth leaves it alone, and stays near Diyanet's calendar in summer.
final class _FifthOfTheNight extends adhan.CalculationParameters {
  new(adhan.CalculationParameters from)
    : super(
        method: from.method,
        fajrAngle: from.fajrAngle,
        ishaAngle: from.ishaAngle,
        ishaInterval: from.ishaInterval,
        maghribAngle: from.maghribAngle,
        madhab: from.madhab,
        rounding: from.rounding,
        polarCircleResolution: from.polarCircleResolution,
        adjustments: from.adjustments,
        methodAdjustments: from.methodAdjustments,
      );

  @override
  Map<adhan.Prayer, double> nightPortions() => const {
    adhan.Prayer.fajr: 1 / 5,
    adhan.Prayer.isha: 1 / 5,
  };
}
