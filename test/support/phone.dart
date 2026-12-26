import 'dart:math';

import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/north_finder.dart';

/// Algiers, from the World Magnetic Model.
const MagneticField earthField = (
  declination: 2,
  inclination: 51,
  strength: 43.8,
);

typedef Vector = List<double>;

/// A phone with imperfect sensors that is turned about, for the compass.
class SimulatedPhone {
  new({
    this.ownMagnetism = const [306, -190, 61],
    Vector systemError = const [0, 0, 0],
    this.hasGyroscope = true,
    this.calibration = Calibration.good,
    int seed = 1,
  }) : systemBias = [
         for (var i = 0; i < 3; i++) ownMagnetism[i] + systemError[i],
       ],
       _random = Random(seed);

  final Vector ownMagnetism;

  /// What the system takes for [ownMagnetism].
  Vector systemBias;
  final bool hasGyroscope;
  Calibration calibration;
  final Random _random;
  final finder = NorthFinder();

  static const _step = 0.02;
  double seconds = 0;

  /// Where the gyroscope started, and how it drifts: 2 degrees a minute.
  static const _start = 77.0;
  double get _drift => _start + seconds * 2 / 60;

  double azimuth = 0;
  double tilt = 0;
  double roll = 0;
  int screenDegrees = 0;

  /// Added to the Earth's field: east, north and up.
  Vector disturbance = const [0, 0, 0];
  CompassSample? sample;

  /// How far off the last answer is.
  double get error {
    final off = (sample!.degrees - azimuth + 540) % 360 - 180;
    return off.abs();
  }

  /// Moves evenly to the new pose. Returns the largest error on the way.
  double move(
    double duration, {
    double? azimuth,
    double? tilt,
    double? roll,
    Vector? disturbance,
  }) {
    final from = (this.azimuth, this.tilt, this.roll, this.disturbance);
    final steps = (duration / _step).round();
    var worst = 0.0;
    for (var i = 1; i <= steps; i++) {
      final share = i / steps;
      double between(double a, double? b) => a + ((b ?? a) - a) * share;
      this.azimuth = between(from.$1, azimuth);
      this.tilt = between(from.$2, tilt);
      this.roll = between(from.$3, roll);
      if (disturbance != null) {
        this.disturbance = [
          for (var k = 0; k < 3; k++) between(from.$4[k], disturbance[k]),
        ];
      }
      _measure();
      if (sample != null) worst = max(worst, error);
    }
    return worst;
  }

  /// Carried about in a building, where the field changes at every step.
  double wander(double duration, double size) {
    var worst = 0.0;
    for (var t = 0.0; t < duration; t += 0.7) {
      worst = max(
        worst,
        move(
          0.7,
          azimuth: azimuth + _noise() * 30,
          tilt: 40 + _noise() * 10,
          roll: _noise() * 8,
          disturbance: [for (var i = 0; i < 3; i++) _noise() * size],
        ),
      );
    }
    return worst;
  }

  /// Along a figure of eight, as the page shows it.
  void figureEight() {
    final center = azimuth;
    for (var i = 0; i < 2; i++) {
      move(0.8, azimuth: center + 80, tilt: 60, roll: 50);
      move(0.8, azimuth: center, tilt: 0, roll: 0);
      move(0.8, azimuth: center - 80, tilt: -40, roll: -60);
      move(0.8, azimuth: center, tilt: 0, roll: 0);
    }
  }

  void _measure() {
    seconds += _step;
    // From the axes of the phone to east, north and up.
    final world = _product(
      _about(2, -azimuth),
      _product(_about(0, tilt), _about(1, roll)),
    );
    final dip = earthField.inclination * pi / 180;
    final field = [
      disturbance[0],
      disturbance[1] + earthField.strength * cos(dip),
      disturbance[2] - earthField.strength * sin(dip),
    ];
    final turned = _rotate((-world.$1, -world.$2, -world.$3, world.$4), field);
    sample = finder.add(
      (
        seconds: seconds,
        rotation: _list(
          hasGyroscope ? _product(_about(2, _drift), world) : world,
        ),
        knowsNorth: !hasGyroscope,
        screenDegrees: screenDegrees,
        field: [
          for (var i = 0; i < 3; i++)
            turned[i] + ownMagnetism[i] + _noise() * 0.5,
        ],
        bias: systemBias,
      ),
      calibration,
      earthField,
    );
  }

  /// From -3 to 3, mostly near zero.
  double _noise() =>
      [for (var i = 0; i < 6; i++) _random.nextDouble() - 0.5]
          .reduce((a, b) => a + b);
}

typedef _Quaternion = (double, double, double, double);

_Quaternion _about(int axis, double degrees) {
  final half = degrees * pi / 360;
  final part = sin(half);
  return (
    axis == 0 ? part : 0,
    axis == 1 ? part : 0,
    axis == 2 ? part : 0,
    cos(half),
  );
}

_Quaternion _product(_Quaternion a, _Quaternion b) {
  final (ax, ay, az, aw) = a;
  final (bx, by, bz, bw) = b;
  return (
    aw * bx + ax * bw + ay * bz - az * by,
    aw * by - ax * bz + ay * bw + az * bx,
    aw * bz + ax * by - ay * bx + az * bw,
    aw * bw - ax * bx - ay * by - az * bz,
  );
}

Vector _rotate(_Quaternion q, Vector v) {
  final (x, y, z, w) = _product(_product(q, (v[0], v[1], v[2], 0)), (
    -q.$1,
    -q.$2,
    -q.$3,
    q.$4,
  ));
  assert(w.abs() < 1e-6, 'a turned vector stays one');
  return [x, y, z];
}

List<double> _list(_Quaternion q) => [q.$1, q.$2, q.$3, q.$4];
