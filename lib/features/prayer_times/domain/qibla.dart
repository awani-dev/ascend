import 'dart:math';

import 'package:ascend/core/angles.dart';
import 'package:ascend/features/location/domain/location.dart';

const kaaba = GeoPoint(21.4224779, 39.8251832);

/// Initial great-circle bearing to the Kaaba, clockwise from true north.
double qiblaBearing(GeoPoint from) {
  final delta = radians(kaaba.longitude - from.longitude);
  final a = radians(from.latitude);
  final b = radians(kaaba.latitude);
  final bearing = atan2(sin(delta), cos(a) * tan(b) - sin(a) * cos(delta));
  return (bearing * 180 / pi + 360) % 360;
}

/// How many degrees the Qibla may be off if [from] is off by [meters]. It
/// hardly matters far away, and a lot close to Makkah. 180 where the Kaaba may
/// be on any side.
double qiblaError(GeoPoint from, double meters) {
  if (from.metersTo(kaaba) <= meters) return 180;
  final bearing = qiblaBearing(from);
  const metersPerDegree = 111195;
  var worst = 0.0;
  for (var step = 0; step < 24; step++) {
    final angle = step * pi / 12;
    final other = GeoPoint(
      from.latitude + meters * cos(angle) / metersPerDegree,
      from.longitude +
          meters *
              sin(angle) /
              (metersPerDegree * max(0.01, cos(radians(from.latitude)))),
    );
    worst = max(worst, turnBetween(bearing, qiblaBearing(other)).abs());
  }
  return worst;
}
