import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:flutter_test/flutter_test.dart';

CompassSample _sample({
  double degrees = 100,
  bool isTrueNorth = false,
  double? error,
  Calibration calibration = Calibration.good,
  bool isDisturbed = false,
}) => (
  degrees: degrees,
  isTrueNorth: isTrueNorth,
  errorDegrees: error,
  calibration: calibration,
  isDisturbed: isDisturbed,
);

const MagneticField _earth = (declination: 3, inclination: 51, strength: 44);

void main() {
  test('magnetic north is corrected to true north', () {
    expect(CompassReading.from(_sample(), _earth).heading, 103);
    expect(CompassReading.from(_sample(degrees: 359), _earth).heading, 2);
    expect(
      CompassReading.from(_sample(degrees: 1), (
        declination: -14,
        inclination: 60,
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
    Accuracy? grade(CompassSample sample, [MagneticField? earth]) =>
        CompassReading.from(sample, earth ?? _earth).accuracy;

    expect(grade(_sample()), Accuracy.high);
    expect(grade(_sample(error: 5)), Accuracy.high);
    expect(grade(_sample(error: 15)), Accuracy.medium);
    expect(grade(_sample(error: 40)), Accuracy.low);
    expect(grade(_sample(calibration: Calibration.fair)), Accuracy.medium);
    expect(
      grade(_sample(error: 5, calibration: Calibration.poor)),
      Accuracy.low,
    );
  });

  test('a magnet is named only while it spoils the direction', () {
    for (final (error, isNamed) in [(5.0, false), (30.0, true)]) {
      final reading = CompassReading.from(
        _sample(error: error, isDisturbed: true),
        _earth,
      );
      expect(reading.hasMagnetNearby, isNamed, reason: '$error');
      expect(reading.isReliable, !isNamed, reason: '$error');
    }
  });

  test('an unsure direction is rough, and a hopeless one is none', () {
    CompassReading at(double error) =>
        CompassReading.from(_sample(error: error), _earth);
    expect(at(18).isApproximate, isFalse);
    expect(at(35).isApproximate, isTrue);
    expect(at(35).isReliable, isFalse);
    expect(at(60).isApproximate, isFalse);
    final silent = CompassReading.from(
      _sample(calibration: Calibration.poor),
      _earth,
    );
    expect(silent.isApproximate, isFalse);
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
      Accuracy.medium,
    );
  });
}
