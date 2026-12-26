import 'dart:math';

double radians(double degrees) => degrees * pi / 180;

/// Degrees from [from] to [to] the short way, positive to the right.
double turnBetween(double from, double to) => ((to - from + 540) % 360) - 180;
