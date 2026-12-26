import 'dart:math';

import 'package:ascend/features/prayer_times/domain/compass.dart';

/// How a phone lies and the magnetic field around it, as measured.
typedef CompassMotion = ({
  /// When, on a clock of its own.
  double seconds,

  /// The quaternion x, y, z, w from the axes of the phone to those of a room
  /// whose z axis points up.
  List<double> rotation,

  /// Whether the y axis of the room is magnetic north. Otherwise it is where
  /// the gyroscope happened to start.
  bool knowsNorth,

  /// How far the picture is turned on the screen: 0, 90, 180 or 270.
  int screenDegrees,

  /// Along the axes of the phone in microtesla, with the magnetism of the
  /// phone itself in it. Null if there is no news.
  List<double>? field,

  /// What the system takes for the magnetism of the phone itself.
  List<double>? bias,
});

/// Finds magnetic north from raw motion and field samples.
///
/// The gyroscope follows every turn at once and no magnet can disturb it, but
/// it does not know where north is. The field does, though a laptop, a desk or
/// the phone itself bends it. So north is kept as a direction in the room of
/// the gyroscope, as the mean of many samples, and a sample counts for less
/// the less it looks like the Earth's field at this place. While the phone
/// turns, what turns with it is the magnetism of the phone, and what stays is
/// the field of the place: that tells them apart.
final class NorthFinder {
  _PhoneMagnetism? _phone;
  double? _last;
  double _lastField = 0;

  /// North as seen by the gyroscope: the weighted sum of its directions.
  double _east = 0;
  double _north = 0;
  double _weight = 0;

  /// The sum of what each sample adds to the variance.
  double _spread = 0;

  /// From 0 to 1, how much of the field lately was not the Earth's.
  double _disturbance = 0;

  /// The last judgement, for a phone without a gyroscope.
  double? _variance;

  /// Older samples fade in this time, as the gyroscope drifts.
  static const _memory = 30.0;

  /// And in this one, once there are clearly better ones.
  static const _shortMemory = 1.0;

  /// What the gyroscope drifts, in radians squared per second.
  static const double _drift = 0.3 * 0.3 * _radians * _radians;
  static const double _radians = pi / 180;

  /// Noise of the sensor and small unevenness of any field, in microtesla.
  static const _noise = 0.8;

  /// Further from the Earth's field than this, something else may be near.
  /// From about here on it can make the direction untrustworthy by itself.
  static const _foreign = 4.0;

  /// How much any field varies as the phone is moved about, as a variance.
  static const _uneven = 4.0;

  /// How much of what the phone may explain is still held against the field.
  static const _suspicion = 0.25;

  /// The distance taken where the Earth's field is not known.
  static const _unknown = 5.0;

  /// How sure "within 5 degrees" is meant: about nine times in ten.
  static const _sure = 1.6;

  /// Null until the field has spoken.
  CompassSample? add(
    CompassMotion motion,
    Calibration calibration,
    MagneticField? earth, {
    double? phoneError,
  }) {
    final room = _Rotation(motion.rotation);
    final elapsed = switch (_last) {
      final last? => (motion.seconds - last).clamp(0.0, 1.0),
      null => 0.0,
    };
    _last = motion.seconds;
    _fade(elapsed, _memory);
    _spread += _weight * _drift * elapsed;
    if (motion.field case final field?) {
      final sinceField = _phone == null
          ? 0.0
          : (motion.seconds - _lastField).clamp(0.0, 1.0);
      _lastField = motion.seconds;
      final phone = (_phone ??= _PhoneMagnetism(
        motion.bias ?? const [0, 0, 0],
        calibration,
      ))..learn(room, field, motion.bias, calibration, sinceField);
      _judge(room, phone, field, earth, sinceField);
    }
    final forward = room.forward(motion.screenDegrees);
    if (motion.knowsNorth) {
      final own = _variance == null ? null : _degrees(_variance!);
      return (
        degrees: forward,
        isTrueNorth: false,
        // As bad as the worse of the two says.
        errorDegrees: switch ((phoneError, own)) {
          (final a?, final b?) => max(a, b),
          (final a, final b) => a ?? b,
        },
        calibration: calibration,
        isDisturbed: _disturbance > 0.5,
      );
    }
    if (_weight == 0) return null;
    final north = atan2(_east, _north) / _radians;
    // Samples that disagree make the mean less sure.
    final agreement = sqrt(_east * _east + _north * _north) / _weight;
    return (
      degrees: (forward - north + 720) % 360,
      isTrueNorth: false,
      errorDegrees: _degrees(_spread / _weight + (1 - agreement)),
      calibration: Calibration.unknown,
      isDisturbed: _disturbance > 0.5,
    );
  }

  static double _degrees(double variance) =>
      min(180, _sure * sqrt(variance) / _radians);

  void _fade(double seconds, double memory) {
    final kept = exp(-seconds / memory);
    _east *= kept;
    _north *= kept;
    _weight *= kept;
    _spread *= kept;
  }

  /// Weighs one sample of the [field].
  void _judge(
    _Rotation room,
    _PhoneMagnetism phone,
    List<double> field,
    MagneticField? earth,
    double seconds,
  ) {
    final [x, y, z] = room.apply(phone.without(field));
    final level = sqrt(x * x + y * y);
    if (level == 0) return;
    double doubtAlong(double x, double y, double z) =>
        phone.varianceAlong(room.inPhone([x, y, z]));
    var expected = level;
    var mismatch = _unknown * _unknown;
    var isForeign = false;
    if (earth != null) {
      final dip = earth.inclination * _radians;
      expected = earth.strength * cos(dip);
      final ahead = level - expected;
      final down = z + earth.strength * sin(dip);
      final aheadDoubt = doubtAlong(x / level, y / level, 0);
      final downDoubt = doubtAlong(0, 0, 1);
      // What the phone's own magnetism may account for mostly is that, as
      // long as it is not known well. Up and down, it turns no direction.
      double unexplained(double off, double doubt) {
        final all = off * off;
        final open = max(0, doubt - _PhoneMagnetism.wellKnown);
        final own = min(all, _sure * _sure * open);
        return all - own * (1 - _suspicion);
      }

      mismatch = unexplained(ahead, aheadDoubt) + unexplained(down, downDoubt);
      // The phone itself is the usual cause, and moving it about is the cure.
      // Something near is blamed only for what the phone can hardly explain.
      isForeign =
          ahead * ahead + down * down > _foreign * _foreign &&
          ahead * ahead / (aheadDoubt + _uneven) +
                  down * down / (downDoubt + _uneven) >
              5;
    }
    // Only an error to the side turns the direction, and that cannot be
    // seen. It is taken to be as large as what can be seen.
    final phoneDoubt = doubtAlong(y / level, -x / level, 0);
    final error = _noise * _noise + phoneDoubt + mismatch;
    final share = max(0.5, min(level, expected));
    // A direction cannot be worse than unknown.
    final double variance = min(3, error / (share * share));
    var doubt = variance;
    if (_weight > 0) {
      final settled = _spread / _weight;
      if (variance < settled / 2) {
        _fade(seconds, _shortMemory);
      } else {
        // The gyroscope saw no turn, so a field that points elsewhere is
        // not to be believed more than what was seen before.
        final off =
            (atan2(x, y) - atan2(_east, _north) + 3 * pi) % (2 * pi) - pi;
        doubt = min(3, variance + off * off * min(1, variance / settled));
      }
    }
    final weight = 1 / doubt;
    _east += weight * x / level;
    _north += weight * y / level;
    _weight += weight;
    _spread += weight * variance;
    _variance = switch (_variance) {
      final before? => before + (variance - before) * 0.1,
      null => variance,
    };
    _disturbance += ((isForeign ? 1 : 0) - _disturbance) * 0.02;
  }
}

/// The magnetism of the phone itself, learned while the phone turns.
///
/// A Kalman filter of six numbers: the field of the place along the axes of
/// the room, and the magnetism of the phone along its own. Every sample is
/// the sum of both.
final class _PhoneMagnetism {
  new(List<double> bias, Calibration calibration)
    : _known = [...bias],
      _state = [0, 0, 0, ...bias],
      _errors = [
        for (var i = 0; i < 6; i++)
          [
            for (var j = 0; j < 6; j++)
              if (i != j)
                0
              else if (i < 3)
                _anyField * _anyField
              else
                _doubt(calibration, i - 3),
          ],
      ];

  /// What the system said last.
  List<double> _known;
  final List<double> _state;
  final List<List<double>> _errors;

  /// More than any field a compass can work in.
  static const double _anyField = 200;

  /// How far a sample may be off.
  static const _sampleVariance = 4.0;

  /// For so many seconds its neighbours are off in the same way. All of them
  /// together say no more than one, or a phone lying still would soon seem
  /// to be known through and through.
  static const _sameFor = 0.25;

  /// The field of the place changes as the phone is moved about.
  static const _placeChange = 2.0;
  static const _phoneChange = 0.0004;

  /// The variance along an axis that is known well.
  static const wellKnown = 6.25;

  /// How far the word of the system can be trusted, as a variance along the
  /// [axis] of the phone. Through the screen it knows less, as a phone is
  /// mostly turned lying flat, which says nothing about that axis. A phone was
  /// seen to be 9 off there while it called itself exact.
  static double _doubt(Calibration calibration, int axis) {
    final off = switch (calibration) {
      Calibration.good => axis == 2 ? 8.0 : 2.5,
      Calibration.fair => axis == 2 ? 8.0 : 5.0,
      Calibration.unknown => 8.0,
      Calibration.poor => 15.0,
    };
    return off * off;
  }

  List<double> without(List<double> field) => [
    for (var i = 0; i < 3; i++) field[i] - _state[3 + i],
  ];

  /// How unsure it is along [axis], given along the axes of the phone.
  double varianceAlong(List<double> axis) {
    var sum = 0.0;
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 3; j++) {
        sum += axis[i] * axis[j] * _errors[3 + i][3 + j];
      }
    }
    return max(0, sum);
  }

  void learn(
    _Rotation room,
    List<double> field,
    List<double>? bias,
    Calibration calibration,
    double seconds,
  ) {
    for (var i = 0; i < 3; i++) {
      _errors[i][i] += _placeChange * seconds;
      _errors[3 + i][3 + i] += _phoneChange * seconds;
    }
    if (bias != null) {
      final isNews = [for (var i = 0; i < 3; i++) (bias[i] - _known[i]).abs()]
          .any((change) => change > 0.3);
      if (isNews) {
        _known = [...bias];
        for (var i = 0; i < 3; i++) {
          final doubt = _doubt(calibration, i);
          // Nothing new to someone who knows better.
          if (_errors[3 + i][3 + i] < doubt / 2) continue;
          _correct(_unit(6, 3 + i), bias[i], doubt);
        }
      }
    }
    final variance =
        _sampleVariance * (seconds > 0 ? max(1, _sameFor / seconds) : 1);
    for (var i = 0; i < 3; i++) {
      _correct(
        [for (var j = 0; j < 3; j++) room.at(j, i), ..._unit(3, i)],
        field[i],
        variance,
      );
    }
  }

  /// Zeros, with a one at [index].
  static List<double> _unit(int length, int index) =>
      List<double>.filled(length, 0)..[index] = 1;

  /// Takes in that [parts] of the state add up to [value].
  void _correct(List<double> parts, double value, double doubt) {
    final carried = [
      for (var i = 0; i < 6; i++)
        [for (var j = 0; j < 6; j++) _errors[i][j] * parts[j]]
            .reduce((a, b) => a + b),
    ];
    var foreseen = 0.0;
    var spread = 0.0;
    for (var i = 0; i < 6; i++) {
      foreseen += parts[i] * _state[i];
      spread += parts[i] * carried[i];
    }
    final surprise = value - foreseen;
    // A leap, as from a magnet passing by, counts for less.
    final total = max(spread + doubt, surprise * surprise / 9);
    for (var i = 0; i < 6; i++) {
      _state[i] += carried[i] / total * surprise;
    }
    for (var i = 0; i < 6; i++) {
      for (var j = 0; j < 6; j++) {
        _errors[i][j] -= carried[i] * carried[j] / total;
      }
    }
  }
}

/// Turns the axes of the phone into those of the room.
extension type _Rotation._(List<List<double>> _rows) {
  factory(List<double> quaternion) {
    var [x, y, z, w] = quaternion;
    final length = sqrt(x * x + y * y + z * z + w * w);
    if (length > 0) {
      x /= length;
      y /= length;
      z /= length;
      w /= length;
    }
    return _Rotation._([
      [1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
      [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
      [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)],
    ]);
  }

  double at(int row, int column) => _rows[row][column];

  List<double> apply(List<double> vector) => [
    for (final row in _rows)
      row[0] * vector[0] + row[1] * vector[1] + row[2] * vector[2],
  ];

  /// The other way round: from the room to the phone.
  List<double> inPhone(List<double> vector) => [
    for (var i = 0; i < 3; i++)
      at(0, i) * vector[0] + at(1, i) * vector[1] + at(2, i) * vector[2],
  ];

  /// Where the user looks, clockwise from the y axis of the room: along the
  /// screen while the phone lies flat, and through it when it stands. In
  /// between, both agree.
  double forward(int screenDegrees) {
    final (axis, sign) = switch (screenDegrees) {
      90 => (0, 1),
      180 => (1, -1),
      270 => (0, -1),
      _ => (1, 1),
    };
    // From lying at 45 degrees to standing at 70.
    final share = ((sign * at(2, axis) - 0.71) / 0.23).clamp(0.0, 1.0);
    double along(int row) =>
        sign * at(row, axis) * (1 - share) - at(row, 2) * share;
    return (atan2(along(0), along(1)) * 180 / pi + 360) % 360;
  }
}
