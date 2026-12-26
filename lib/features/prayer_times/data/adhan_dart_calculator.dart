import 'package:adhan_dart/adhan_dart.dart' as adhan;
import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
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
    required GeoPoint point,
    required CalculationSettings settings,
  }) {
    final coordinates = adhan.Coordinates(point.latitude, point.longitude);
    final parameters = _parameters(settings, coordinates);
    adhan.PrayerTimes timesFor(CivilDate day) => adhan.PrayerTimes(
      date: DateTime.utc(day.year, day.month, day.day),
      coordinates: coordinates,
      calculationParameters: parameters,
    );

    final today = timesFor(date);
    final nextFajr = timesFor(date.addDays(1)).fajr.toUtc();
    final times = {
      Prayer.fajr: today.fajr.toUtc(),
      Prayer.sunrise: today.sunrise.toUtc(),
      Prayer.dhuhr: today.dhuhr.toUtc(),
      Prayer.asr: today.asr.toUtc(),
      Prayer.maghrib: today.maghrib.toUtc(),
      Prayer.isha: today.isha.toUtc(),
    };
    final maghrib = times[Prayer.maghrib]!;
    if (!_isOrdered([...times.values, nextFajr])) {
      return const Err(PrayerTimesUnavailable());
    }
    final sun = _sun(date, coordinates);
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

  /// The sun itself, without any correction.
  static adhan.PrayerTimes _sun(
    CivilDate date,
    adhan.Coordinates coordinates,
  ) => adhan.PrayerTimes(
    date: DateTime.utc(date.year, date.month, date.day),
    coordinates: coordinates,
    calculationParameters: adhan.CalculationMethodParameters.muslimWorldLeague()
      ..methodAdjustments = {for (final p in adhan.Prayer.values) p: 0}
      ..polarCircleResolution = adhan.PolarCircleResolution.aqrabBalad,
  );

  /// From the sun being a spear's length up, about 15 minutes after it rises,
  /// until shortly before it stands at its highest. Measured from the sun
  /// itself, so corrections to the shown times cannot move it into the times
  /// when prayer is discouraged.
  static DuhaWindow? _duha(adhan.PrayerTimes sun, DateTime shownSunrise) {
    final risen = sun.sunrise.toUtc().add(_spearLength);
    final start = risen.isBefore(shownSunrise) ? shownSunrise : risen;
    final end = sun.dhuhr.toUtc().subtract(_nearNoon);
    return end.isAfter(start) ? (start: start, end: end) : null;
  }

  /// Begins with the sun itself, and ends no earlier than the time shown for
  /// the prayer that follows.
  static List<ForbiddenWindow> _forbidden(
    adhan.PrayerTimes sun,
    Map<Prayer, DateTime> shown,
    DuhaWindow? duha,
  ) {
    // On such short days they would run into each other.
    if (duha == null) return const [];
    DateTime later(DateTime a, DateTime b) => a.isAfter(b) ? a : b;
    final sunrise = sun.sunrise.toUtc();
    final risen = sunrise.isBefore(shown[Prayer.sunrise]!)
        ? sunrise
        : shown[Prayer.sunrise]!;
    final sunset = sun.maghrib.toUtc();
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
        end: later(sun.dhuhr.toUtc(), shown[Prayer.dhuhr]!),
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

  adhan.CalculationParameters _parameters(
    CalculationSettings settings,
    adhan.Coordinates coordinates,
  ) => _base(settings.method)
    ..madhab = switch (settings.madhab) {
      AsrMadhab.shafi => adhan.Madhab.shafi,
      AsrMadhab.hanafi => adhan.Madhab.hanafi,
    }
    ..highLatitudeRule = switch (settings.highLatitude) {
      // The package's own suggestion looks at northern latitudes only.
      HighLatitudeMode.automatic =>
        coordinates.latitude.abs() > 48
            ? adhan.HighLatitudeRule.seventhOfTheNight
            : adhan.HighLatitudeRule.middleOfTheNight,
      HighLatitudeMode.middleOfNight => adhan.HighLatitudeRule.middleOfTheNight,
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

  static adhan.CalculationParameters _base(PrayerMethod method) =>
      switch (method) {
        PrayerMethod.muslimWorldLeague =>
          adhan.CalculationMethodParameters.muslimWorldLeague(),
        PrayerMethod.egyptian => adhan.CalculationMethodParameters.egyptian(),
        PrayerMethod.ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
        PrayerMethod.karachi => adhan.CalculationMethodParameters.karachi(),
        PrayerMethod.northAmerica =>
          adhan.CalculationMethodParameters.northAmerica(),
        PrayerMethod.moonsighting =>
          adhan.CalculationMethodParameters.moonsightingCommittee(),
        PrayerMethod.algerian => adhan.CalculationMethodParameters.algerian(),
        PrayerMethod.tunisian => adhan.CalculationMethodParameters.tunisia(),
        PrayerMethod.moroccan => adhan.CalculationMethodParameters.morocco(),
        PrayerMethod.france => adhan.CalculationMethodParameters.france(),
        PrayerMethod.portugal => adhan.CalculationMethodParameters.portugal(),
        PrayerMethod.turkiye => adhan.CalculationMethodParameters.turkiye(),
        PrayerMethod.russia => adhan.CalculationMethodParameters.russia(),
        PrayerMethod.dubai => _dubai(),
        PrayerMethod.gulf => adhan.CalculationMethodParameters.gulfRegion(),
        PrayerMethod.kuwait => adhan.CalculationMethodParameters.kuwait(),
        PrayerMethod.qatar => adhan.CalculationMethodParameters.qatar(),
        PrayerMethod.jordan => adhan.CalculationMethodParameters.jordan(),
        PrayerMethod.singapore => adhan.CalculationMethodParameters.singapore(),
        PrayerMethod.indonesian =>
          adhan.CalculationMethodParameters.indonesian(),
        PrayerMethod.tehran => adhan.CalculationMethodParameters.tehran(),
        PrayerMethod.jafari => adhan.CalculationMethodParameters.jafari(),
      };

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
