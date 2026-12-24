import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_scene.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Kept once read: the cities never change while the app runs.
final _citiesProvider = FutureProvider<List<GeoPoint>>(
  (ref) => ref.watch(servicesProvider).cities.points(),
);

/// The Earth with the shortest way from the user to the Kaaba, which is the
/// direction of the Qibla. Its land is drawn by the cities the app knows, so it
/// needs no map. North is at the top.
class QiblaGlobe extends ConsumerWidget {
  const new({required this.from, this.isLarge = false, super.key});

  final GeoPoint from;
  final bool isLarge;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        painter: _GlobePainter(
          from: from,
          cities: ref.watch(_citiesProvider).value ?? const [],
          isLarge: isLarge,
          tones: SceneTones.of(Theme.of(context).colorScheme),
        ),
      ),
    ),
  );
}

typedef _Vector = (double, double, double);

class _GlobePainter extends CustomPainter {
  const new({
    required this.from,
    required this.cities,
    required this.isLarge,
    required this.tones,
  });

  final GeoPoint from;
  final List<GeoPoint> cities;
  final bool isLarge;
  final SceneTones tones;

  static _Vector _vector(GeoPoint point) {
    final latitude = point.latitude * pi / 180;
    final longitude = point.longitude * pi / 180;
    return (
      cos(latitude) * cos(longitude),
      cos(latitude) * sin(longitude),
      sin(latitude),
    );
  }

  /// A share [t] of the way along the great circle from [a] to [b].
  static _Vector _along(_Vector a, _Vector b, double t) {
    final angle = acos((a.$1 * b.$1 + a.$2 * b.$2 + a.$3 * b.$3).clamp(-1, 1));
    if (angle < 1e-6) return a;
    final u = sin((1 - t) * angle) / sin(angle);
    final v = sin(t * angle) / sin(angle);
    return (a.$1 * u + b.$1 * v, a.$2 * u + b.$2 * v, a.$3 * u + b.$3 * v);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 2;
    final start = _vector(from);
    final end = _vector(kaaba);
    // Seen from above the middle of the way, so both ends are on this side.
    final (x, y, z) = _along(start, end, 0.5);
    final latitude = asin(z.clamp(-1, 1));
    final longitude = atan2(y, x);
    final (sinLat, cosLat) = (sin(latitude), cos(latitude));
    final (sinLon, cosLon) = (sin(longitude), cos(longitude));

    /// Where a point is, and how far on this side, from 1 to -1.
    (Offset, double) project(_Vector point) {
      final (x, y, z) = point;
      final ahead = x * cosLon + y * sinLon;
      final right = y * cosLon - x * sinLon;
      return (
        center + Offset(right, -(z * cosLat - ahead * sinLat)) * radius,
        z * sinLat + ahead * cosLat,
      );
    }

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center - Offset(radius * 0.35, radius * 0.4),
          radius * 1.35,
          [tones.globeLit, tones.globe],
        ),
    );
    // In a few groups by depth, so thousands of dots are a few drawings.
    const groups = 4;
    final dots = List.generate(groups, (_) => <double>[]);
    for (final city in cities) {
      final (at, depth) = project(_vector(city));
      if (depth <= 0) continue;
      dots[min(groups - 1, (depth * groups).floor())]
        ..add(at.dx)
        ..add(at.dy);
    }
    for (final (index, points) in dots.indexed) {
      final depth = (index + 0.5) / groups;
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(points),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = (isLarge ? 2.0 : 1.1) * (0.6 + 0.4 * depth)
          ..color = tones.accent.withValues(alpha: 0.2 + 0.6 * depth),
      );
    }
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isLarge ? 2 : 3
        ..color = isLarge ? tones.accent.withValues(alpha: 0.5) : tones.ink,
    );

    final way = Path();
    for (var i = 0; i <= 40; i++) {
      final (Offset(:dx, :dy), _) = project(_along(start, end, i / 40));
      i == 0 ? way.moveTo(dx, dy) : way.lineTo(dx, dy);
    }
    canvas
      ..drawPath(
        way,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = isLarge ? 4 : 2.4
          ..color = tones.ink,
      )
      ..drawCircle(
        project(start).$1,
        isLarge ? 8 : 4,
        Paint()..color = tones.globe,
      )
      ..drawCircle(
        project(start).$1,
        isLarge ? 6 : 3,
        Paint()..color = tones.ink,
      );
    paintKaabaIcon(
      canvas,
      project(end).$1,
      side: isLarge ? 30 : 13,
      edge: tones.ink,
    );
  }

  @override
  bool shouldRepaint(_GlobePainter old) =>
      old.from != from ||
      old.cities != cities ||
      old.isLarge != isLarge ||
      old.tones != tones;
}
