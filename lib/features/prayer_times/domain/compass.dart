import 'package:ascend/core/angles.dart';

/// How far the sensor trusts itself.
enum Calibration { unknown, poor, fair, good }

/// What the phone's sensors say, before any correction.
typedef CompassSample = ({
  double degrees,

  /// Whether [degrees] is from true north rather than magnetic north.
  bool isTrueNorth,

  /// Likely error in degrees, when the phone gives one.
  double? errorDegrees,
  Calibration calibration,

  /// Whether the field around the phone is clearly not only the Earth's.
  bool isDisturbed,
});

/// The Earth's own field at a place, from the World Magnetic Model.
typedef MagneticField = ({
  /// Degrees from true north to magnetic north, positive to the east.
  double declination,

  /// Degrees below the horizon, negative above it.
  double inclination,

  /// In microtesla.
  double strength,
});

/// How far a sensor can be trusted: the compass, or the satellites.
enum Accuracy { low, medium, high }

/// A heading from true north, with how far it can be trusted.
final class CompassReading {
  const new({
    required this.heading,
    required this.accuracy,
    required this.errorDegrees,
    required this.hasMagnetNearby,
  });

  /// [earth] is null where the phone has no model of the Earth's field.
  factory from(CompassSample sample, MagneticField? earth) {
    final error = switch (sample.errorDegrees) {
      final degrees? when degrees > 0 => degrees,
      _ => null,
    };
    final isCorrected = sample.isTrueNorth || earth != null;
    final grades = [
      if (error != null)
        switch (error) {
          <= 10 => Accuracy.high,
          <= 20 => Accuracy.medium,
          _ => Accuracy.low,
        },
      ?switch (sample.calibration) {
        Calibration.unknown => null,
        Calibration.poor => Accuracy.low,
        Calibration.fair => Accuracy.medium,
        Calibration.good => Accuracy.high,
      },
    ];
    // Magnetic north can be many degrees from true north.
    if (grades.isNotEmpty && !isCorrected) grades.add(Accuracy.medium);
    // As good as the worst sign says.
    final accuracy = grades.isEmpty
        ? null
        : grades.reduce((a, b) => a.index < b.index ? a : b);
    return CompassReading(
      heading:
          (sample.degrees +
              (sample.isTrueNorth ? 0 : earth?.declination ?? 0) +
              360) %
          360,
      accuracy: accuracy,
      errorDegrees: error,
      // A magnet does no harm while the direction from before still holds.
      hasMagnetNearby: sample.isDisturbed && accuracy == Accuracy.low,
    );
  }

  final double heading;

  /// Null when the phone says nothing about it.
  final Accuracy? accuracy;
  final double? errorDegrees;
  final bool hasMagnetNearby;

  bool get isReliable => accuracy != Accuracy.low;

  /// Beyond this, a direction would only mislead.
  static const _widest = 45;

  /// Too unsure to confirm anything, but good enough for a rough direction.
  bool get isApproximate =>
      !isReliable && errorDegrees != null && errorDegrees! <= _widest;

  /// Degrees to turn to face [bearing], from -180 to 180.
  double turnTo(double bearing) => turnBetween(heading, bearing);
}
