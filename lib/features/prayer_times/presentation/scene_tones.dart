import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of the 3D view. All come from the accent the user picked, and
/// they are light in the light theme and dark in the dark one.
@immutable
class SceneTones {
  factory of(ThemeData theme) {
    final scheme = theme.colorScheme;
    final page = theme.scaffoldBackgroundColor;
    final accent = HSLColor.fromColor(scheme.primary);
    Color tone(double lightness, [double alpha = 1]) => HSLColor.fromAHSL(
      alpha,
      accent.hue,
      min(accent.saturation, 0.5),
      lightness,
    ).toColor();
    return scheme.brightness == Brightness.dark
        ? SceneTones._(
            sky: [page, tone(0.11), tone(0.32)],
            ground: [tone(0.16), tone(0.07), page],
            pathNear: tone(0.3),
            accent: scheme.primary,
            ink: Colors.white,
            hasStars: true,
          )
        : SceneTones._(
            sky: [page, tone(0.92), tone(0.8)],
            ground: [tone(0.84), tone(0.92), page],
            pathNear: tone(0.72),
            accent: scheme.primary,
            ink: scheme.onSurface,
            hasStars: false,
          );
  }

  const new _({
    required this.sky,
    required this.ground,
    required this.pathNear,
    required this.accent,
    required this.ink,
    required this.hasStars,
  });

  /// From the top down to the horizon.
  final List<Color> sky;

  /// From the horizon down.
  final List<Color> ground;
  final Color pathNear;
  final Color accent;

  /// Letters and marks.
  final Color ink;
  final bool hasStars;

  @override
  bool operator ==(Object other) =>
      other is SceneTones &&
      listEquals(other.sky, sky) &&
      listEquals(other.ground, ground) &&
      other.pathNear == pathNear &&
      other.accent == accent &&
      other.ink == ink &&
      other.hasStars == hasStars;

  @override
  int get hashCode => Object.hash(
    Object.hashAll(sky),
    Object.hashAll(ground),
    pathNear,
    accent,
    ink,
    hasStars,
  );
}
