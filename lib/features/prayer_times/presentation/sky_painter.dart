import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:ascend/features/prayer_times/presentation/sky_scene.dart';
import 'package:material_ui/material_ui.dart';

/// The living sky on home. From back to front: the air, stars that turn with
/// the night, hills that end in the colour of the page, and in front of them
/// the way of the sun with the prayers on it. The land and the way are the same
/// by day and by night. Only the light changes.
class SkyPainter extends CustomPainter {
  new({
    required this.frame,
    required this.air,
    required this.wayHeight,
    required this.figureHeight,
    required this.rightToLeft,
    required this.land,
    required super.repaint,
  });

  final SkyFrame Function() frame;
  final SkyAirRenderer air;

  /// The room for the way of the sun, at the foot of the sky. The countdown is
  /// above it, and the bar above that.
  final double wayHeight;
  final double figureHeight;
  final bool rightToLeft;

  /// The colour of the page below.
  final Color land;

  /// Beside the countdown, as a share of the width.
  static const figureMargin = 0.2;

  static double _smooth(double from, double to, double x) {
    final t = ((x - from) / (to - from)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (:sky, :seconds, :span, :at, :scrolled) = frame();
    final path = SkyPath.of(
      span,
      size: size,
      height: wayHeight,
      rightToLeft: rightToLeft,
    );
    final now = span == null ? 0.0 : span.fraction(at).clamp(0.0, 1.0);
    final body = path.at(now);
    final hours = span == null
        ? 0.0
        : at.difference(span.start).inSeconds / 3600;

    // By night the sky still glows where the sun went down, and later where it
    // will come up.
    var (sun, sunPower, warmth) = (body, 0.0, 0.0);
    if (span != null && span.isDayAt(at)) {
      final height = math.sin(
        math.pi * (now - path.sunrise) / (path.sunset - path.sunrise),
      );
      sunPower = 0.8 + 0.2 * height;
      warmth = 1 - _smooth(0.02, 0.55, height);
    } else if (span != null) {
      // Counted within this one day, whose night is at both of its ends.
      final isEvening = !at.isBefore(span.sunset);
      final below = isEvening
          ? at.difference(span.sunset).inSeconds / 60
          : span.sunrise.difference(at).inSeconds / 60;
      sun = path
          .at(isEvening ? path.sunset : path.sunrise)
          .translate(0, 4 + below * 0.7);
      sunPower = 0.8 * math.exp(-below / 24);
      warmth = 1;
    }
    final light = SkyAirRenderer.light(warmth);
    final figureTop = size.height - wayHeight - figureHeight;
    // The heavens turn around a point below the land.
    final pole = Offset(size.width / 2, size.height * 1.38);
    final turn = hours * math.pi / 12 * (rightToLeft ? -1 : 1);

    canvas
      ..save()
      // A little further down than its own edge, so no line shows between the
      // land and the page.
      ..clipRect(Rect.fromLTRB(0, 0, size.width, size.height + 1));
    air.paint(canvas, (
      size: size,
      horizon: path.horizon,
      sky: sky,
      seconds: seconds,
      hours: hours,
      seed: span == null
          ? 0
          : span.start.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
      sun: sun,
      sunPower: sunPower,
      warmth: warmth,
      pole: pole,
      turn: turn,
      header: Rect.fromLTRB(0, 0, size.width, figureTop),
      figure: Rect.fromLTRB(
        size.width * figureMargin,
        figureTop,
        size.width * (1 - figureMargin),
        // The name of Dhuhr, under the top of the way, is in the sky too.
        size.height - wayHeight * 0.7,
      ),
    ));
    if (sky.darkness > 0) {
      _drawStars(canvas, path, pole, turn, sky.darkness, seconds);
      _drawMeteor(canvas, path, sky.darkness, seconds);
    }
    _drawLand(
      canvas,
      path,
      sky,
      sun.dx,
      light.withValues(alpha: sunPower * (0.25 + 0.75 * warmth)),
      scrolled,
    );
    // The way has no ends: on one edge the sun leaves, and on the other it
    // comes back.
    final suns = [
      if (span != null) body,
      if (span != null && body.dx < _bloom) body.translate(size.width, 0),
      if (span != null && body.dx > size.width - _bloom)
        body.translate(-size.width, 0),
    ];
    for (final sun in suns) {
      _drawGlow(canvas, sun, seconds);
    }
    _drawPage(canvas, size);
    if (span != null) {
      _drawArc(canvas, path, now);
      for (final sun in suns) {
        _drawDisc(canvas, sun);
      }
      for (final mark in span.marks) {
        // A very late Isha may fall into the next of these days.
        _drawMark(canvas, path, span.fraction(mark.at) % 1, now);
      }
    }
    canvas.restore();
  }

  /// The sun has this one colour all day and all night, also under the horizon.
  /// Only the air around it changes.
  static final sunlight = SkyAirRenderer.light(0);

  static const _ground = Color(0xFF0B0F1F);

  static const _sunRadius = 15.0;
  static const _gapRadius = 26.0;

  /// How far the light of the sun reaches at most.
  static const _bloom = _sunRadius * 3.4;

  /// The way so far, brighter towards the sun, and the way to go.
  void _drawArc(Canvas canvas, SkyPath path, double now) {
    final light = sunlight;
    void draw(double from, double to, Paint paint) {
      if (to <= from) return;
      canvas.drawPath(
        path.between(from, to),
        paint
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
    }

    // Open around the body itself.
    final gap = _gapRadius / path.size.width;
    Paint trail(double low, double high, double width) => Paint()
      ..strokeWidth = width
      ..shader = ui.Gradient.linear(
        Offset(path.at(0).dx, 0),
        Offset(path.at(math.max(now, 0.05)).dx, 0),
        [light.withValues(alpha: low), light.withValues(alpha: high)],
      );
    draw(0, now - gap, trail(0, 0.12, 8));
    draw(0, now - gap, trail(0.25, 0.95, 2.6));
    draw(
      now + gap,
      1,
      Paint()
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.34),
    );
  }

  /// The dot of a prayer. In front of the sun it turns dark. The way then shows
  /// across the sun too, as a dot alone in the middle would look like an eye.
  void _drawMark(Canvas canvas, SkyPath path, double mark, double now) {
    final at = path.at(mark);
    final sun = path.at(now);
    final color = mark <= now ? sunlight : Colors.white;
    final onSun = 1 - _smooth(_sunRadius, _gapRadius, (at - sun).distance);
    if (onSun > 0) {
      canvas
        ..save()
        ..clipPath(
          Path()..addOval(Rect.fromCircle(center: sun, radius: _sunRadius)),
        )
        ..drawPath(
          path.between(math.max(0, now - 0.1), math.min(1, now + 0.1)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = _ground.withValues(alpha: 0.7 * onSun),
        )
        ..restore();
    }
    canvas
      ..drawCircle(at, 9, Paint()..color = color.withValues(alpha: 0.2))
      ..drawCircle(at, 4.5 + 1.5 * onSun, Paint()..color = color)
      ..drawCircle(at, 4.5, Paint()..color = _ground.withValues(alpha: onSun));
  }

  /// The light around the sun. The page below covers it.
  void _drawGlow(Canvas canvas, Offset center, double seconds) {
    final breath =
        math.sin(seconds * 0.8) * 0.5 + math.sin(seconds * 1.9) * 0.2;
    final bloom = _sunRadius * (3.1 + 0.22 * breath);
    canvas.drawCircle(
      center,
      bloom,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          bloom,
          [
            sunlight.withValues(alpha: 0.85),
            sunlight.withValues(alpha: 0.3),
            sunlight.withValues(alpha: 0),
          ],
          const [0.25, 0.48, 1],
        ),
    );
  }

  /// White-hot in the middle, and the same by day and by night.
  void _drawDisc(Canvas canvas, Offset center) => canvas.drawCircle(
    center,
    _sunRadius,
    Paint()
      ..shader = ui.Gradient.radial(
        center,
        _sunRadius,
        [
          for (final white in const [1.0, 0.65, 0.12])
            Color.lerp(sunlight, Colors.white, white)!,
        ],
        const [0, 0.6, 1],
      ),
  );

  /// Fixed stars around the pole: angle, distance as a share of the reach,
  /// and brightness. A few are bright and most are faint, as in the real sky.
  static final List<({double angle, double distance, double bright})> _stars =
      () {
        final random = math.Random(7);
        return [
          for (var i = 0; i < 900; i++)
            (
              angle: random.nextDouble() * 2 * math.pi,
              distance: math.sqrt(random.nextDouble()),
              bright: math.pow(random.nextDouble(), 5).toDouble(),
            ),
        ];
      }();

  void _drawStars(
    Canvas canvas,
    SkyPath path,
    Offset pole,
    double turn,
    double darkness,
    double seconds,
  ) {
    final reach = (pole - Offset.zero).distance;
    // Each group twinkles in its own time.
    const sizes = 3;
    const beats = 4;
    final groups = List.generate(sizes * beats, (_) => <double>[]);
    for (final (index, star) in _stars.indexed) {
      final at =
          pole + Offset.fromDirection(star.angle + turn, star.distance * reach);
      if (at.dx < 0 || at.dx > path.size.width || at.dy < 0) continue;
      // They thin out towards the haze of the horizon.
      final up = (path.horizon - at.dy) / path.horizon;
      if (up < 0.03 || (index % 10) / 10 > up * 5) continue;
      final size = star.bright > 0.55
          ? 2
          : star.bright > 0.12
          ? 1
          : 0;
      groups[size * beats + index % beats]
        ..add(at.dx)
        ..add(at.dy);
    }
    for (final (index, points) in groups.indexed) {
      if (points.isEmpty) continue;
      final size = index ~/ beats;
      final beat = index % beats;
      final twinkle =
          0.5 + 0.5 * math.sin(seconds * (1.1 + beat * 0.45) + beat * 1.9);
      final color = switch (beat) {
        0 => const Color(0xFFFFE9CF),
        1 => const Color(0xFFCFDCFF),
        _ => Colors.white,
      };
      canvas.drawRawPoints(
        ui.PointMode.points,
        Float32List.fromList(points),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = const [1.1, 1.7, 2.6][size]
          ..color = color.withValues(
            alpha:
                darkness *
                (const [0.3, 0.5, 0.75][size] + 0.22 * twinkle).clamp(0, 1),
          ),
      );
    }
  }

  static const _betweenMeteors = 19.0;

  /// Now and then a meteor, for less than a second.
  void _drawMeteor(
    Canvas canvas,
    SkyPath path,
    double darkness,
    double seconds,
  ) {
    final count = seconds ~/ _betweenMeteors;
    final t = (seconds - count * _betweenMeteors) / 0.9;
    if (count == 0 || t > 1 || darkness < 0.7) return;
    final random = math.Random(count);
    final side = random.nextBool() ? 1.0 : -1.0;
    final from = Offset(
      path.size.width * (0.5 - side * (0.1 + 0.3 * random.nextDouble())),
      path.horizon * (0.12 + 0.2 * random.nextDouble()),
    );
    final way = Offset(side * path.size.width * 0.42, path.horizon * 0.26);
    final head = from + way * Curves.easeOut.transform(t);
    final tail = head - way * (0.38 * math.sin(math.pi * t));
    final shine = darkness * math.sin(math.pi * t);
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..shader = ui.Gradient.linear(tail, head, [
          Colors.white.withValues(alpha: 0),
          Colors.white.withValues(alpha: 0.9 * shine),
        ]),
    );
  }

  /// Two ridges with mist between them. They catch the light, and move less
  /// than the page when it scrolls.
  void _drawLand(
    Canvas canvas,
    SkyPath path,
    Sky sky,
    double lightX,
    Color light,
    double scrolled,
  ) {
    final size = path.size;
    final horizon = path.horizon;
    Paint shine(double strength) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = ui.Gradient.radial(
        Offset(lightX, horizon),
        size.width * 0.42,
        [
          light.withValues(alpha: light.a * strength),
          light.withValues(alpha: 0),
        ],
      );
    final far = landPath(size, horizon + 2 + scrolled * 0.1, 30, 1.9);
    final middle = landPath(size, horizon + 8 + scrolled * 0.05, 22, 3.4);
    final farColor = Color.lerp(sky.horizon, sky.top, 0.8)!;
    final mist = Rect.fromLTRB(0, horizon - 16, size.width, horizon + 12);
    canvas
      ..drawPath(far, Paint()..color = farColor)
      ..drawPath(far, shine(0.8))
      ..drawRect(
        mist,
        Paint()
          ..shader = ui.Gradient.linear(mist.topCenter, mist.bottomCenter, [
            sky.horizon.withValues(alpha: 0),
            Color.lerp(sky.horizon, Colors.white, 0.22)!.withValues(alpha: 0.2),
          ]),
      )
      ..drawPath(middle, Paint()..color = Color.lerp(sky.top, _ground, 0.72)!)
      ..drawPath(middle, shine(0.5));
  }

  /// The nearest hill, in the colour of the page.
  void _drawPage(Canvas canvas, Size size) {
    canvas
      ..drawPath(
        landPath(size, size.height - 12, 18, 0.6),
        Paint()..color = land,
      )
      ..drawRect(
        Rect.fromLTRB(0, size.height - 2, size.width, size.height + 1),
        Paint()..color = land,
      );
  }

  // The frame is read while painting, so any rebuild may change it.
  @override
  bool shouldRepaint(SkyPainter old) => true;
}
