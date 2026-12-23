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

  /// Strength of the magnetic field around the phone, in microtesla.
  double? field,
});

/// The Earth's own field at a place, from the World Magnetic Model.
typedef MagneticField = ({
  /// Degrees from true north to magnetic north, positive to the east.
  double declination,

  /// In microtesla.
  double strength,
});

enum CompassAccuracy { low, medium, high }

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
    final field = sample.field;
    final share = field == null || earth == null
        ? null
        : field / earth.strength;
    final hasMagnet =
        share != null && (share < _weakestShare || share > _strongestShare);
    final error = switch (sample.errorDegrees) {
      final degrees? when degrees > 0 => degrees,
      _ => null,
    };
    final isCorrected = sample.isTrueNorth || earth != null;
    final grades = [
      if (hasMagnet) CompassAccuracy.low,
      if (error != null)
        switch (error) {
          <= 10 => CompassAccuracy.high,
          <= 20 => CompassAccuracy.medium,
          _ => CompassAccuracy.low,
        },
      ?switch (sample.calibration) {
        Calibration.unknown => null,
        Calibration.poor => CompassAccuracy.low,
        Calibration.fair => CompassAccuracy.medium,
        Calibration.good => CompassAccuracy.high,
      },
    ];
    // Magnetic north can be many degrees from true north.
    if (grades.isNotEmpty && !isCorrected) grades.add(CompassAccuracy.medium);
    return CompassReading(
      heading:
          (sample.degrees +
              (sample.isTrueNorth ? 0 : earth?.declination ?? 0) +
              360) %
          360,
      // As good as the worst sign says.
      accuracy: grades.isEmpty
          ? null
          : grades.reduce((a, b) => a.index < b.index ? a : b),
      errorDegrees: error,
      hasMagnetNearby: hasMagnet,
    );
  }

  /// Metal and magnets make the field clearly weaker or stronger than the
  /// Earth's.
  static const _weakestShare = 0.6;
  static const _strongestShare = 1.5;

  final double heading;

  /// Null when the phone says nothing about it.
  final CompassAccuracy? accuracy;
  final double? errorDegrees;
  final bool hasMagnetNearby;

  bool get isReliable => accuracy != CompassAccuracy.low;

  /// Degrees to turn to face [bearing], from -180 to 180.
  double turnTo(double bearing) => ((bearing - heading + 540) % 360) - 180;
}
