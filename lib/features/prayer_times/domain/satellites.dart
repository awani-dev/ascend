import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';

/// Whether the phone can listen to satellites, and if not, why.
enum SatelliteAccess { on, notAllowed, turnedOff, unavailable }

/// What the phone hears from satellites at one moment.
final class SatelliteReading {
  const new({
    required this.access,
    this.used,
    this.inView,
    this.fix,
    this.age = Duration.zero,
  });

  final SatelliteAccess access;

  /// How many the position comes from. Null where the phone does not tell.
  final int? used;

  /// How many are heard at all.
  final int? inView;

  /// The last position since the page is open, and how old it is.
  final LocationFix? fix;
  final Duration age;

  /// A position comes every second. Without one for this long, the satellites
  /// are lost.
  static const _lost = Duration(seconds: 10);

  bool get isFound =>
      access == SatelliteAccess.on && fix != null && age < _lost;

  /// Null while there is no position, or none that says how exact it is.
  Accuracy? get accuracy => switch (fix?.accuracyMeters) {
    final meters? when isFound => switch (meters) {
      <= 10 => Accuracy.high,
      <= 30 => Accuracy.medium,
      _ => Accuracy.low,
    },
    _ => null,
  };
}
