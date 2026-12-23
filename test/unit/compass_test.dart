import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:flutter_test/flutter_test.dart';

CompassSample _sample({
  double degrees = 100,
  bool isTrueNorth = false,
  double? error,
  Calibration calibration = Calibration.good,
  double? field,
}) => (
  degrees: degrees,
  isTrueNorth: isTrueNorth,
  errorDegrees: error,
  calibration: calibration,
  field: field,
);

const MagneticField _earth = (declination: 3, strength: 44);

void main() {
  test('magnetic north is corrected to true north', () {
    expect(CompassReading.from(_sample(), _earth).heading, 103);
    expect(CompassReading.from(_sample(degrees: 359), _earth).heading, 2);
    expect(
      CompassReading.from(_sample(degrees: 1), (
        declination: -14,
        strength: 50,
      )).heading,
      347,
    );
    expect(
      CompassReading.from(_sample(isTrueNorth: true), _earth).heading,
      100,
    );
  });

  test('the turn takes the short way round', () {
    final reading = CompassReading.from(_sample(degrees: 347), _earth);
    expect(reading.turnTo(10), 20);
    expect(reading.turnTo(330), -20);
  });

  test('accuracy follows the worst sign', () {
    CompassAccuracy? grade(CompassSample sample, [MagneticField? earth]) =>
        CompassReading.from(sample, earth ?? _earth).accuracy;

    expect(grade(_sample()), CompassAccuracy.high);
    expect(grade(_sample(error: 5)), CompassAccuracy.high);
    expect(grade(_sample(error: 15)), CompassAccuracy.medium);
    expect(grade(_sample(error: 40)), CompassAccuracy.low);
    expect(
      grade(_sample(calibration: Calibration.fair)),
      CompassAccuracy.medium,
    );
    expect(
      grade(_sample(error: 5, calibration: Calibration.poor)),
      CompassAccuracy.low,
    );
  });

  test('a magnet nearby makes it unreliable', () {
    for (final (field, isNear) in [(44.0, false), (90.0, true), (15.0, true)]) {
      final reading = CompassReading.from(_sample(field: field), _earth);
      expect(reading.hasMagnetNearby, isNear, reason: '$field');
      expect(reading.isReliable, !isNear, reason: '$field');
    }
  });

  test('nothing is claimed when the phone says nothing', () {
    final reading = CompassReading.from(
      _sample(calibration: Calibration.unknown, error: 0),
      _earth,
    );
    expect(reading.accuracy, isNull);
    expect(reading.errorDegrees, isNull);
  });

  test('an uncorrected heading is never called highly accurate', () {
    expect(
      CompassReading.from(_sample(error: 3), null).accuracy,
      CompassAccuracy.medium,
    );
  });
}
