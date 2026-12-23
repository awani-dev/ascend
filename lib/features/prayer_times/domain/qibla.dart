import 'dart:math';

import 'package:ascend/features/location/domain/location.dart';

/// Initial great-circle bearing to the Kaaba, clockwise from true north.
double qiblaBearing(GeoPoint from) {
  const kaaba = GeoPoint(21.4224779, 39.8251832);
  double rad(double degrees) => degrees * pi / 180;
  final delta = rad(kaaba.longitude - from.longitude);
  final a = rad(from.latitude);
  final b = rad(kaaba.latitude);
  final bearing = atan2(sin(delta), cos(a) * tan(b) - sin(a) * cos(delta));
  return (bearing * 180 / pi + 360) % 360;
}
