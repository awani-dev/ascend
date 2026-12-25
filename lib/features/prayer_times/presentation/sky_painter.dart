import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:ascend/features/prayer_times/presentation/sky_scene.dart';
import 'package:material_ui/material_ui.dart';

/// One instant of the scene.

/// The living sky on home. From back to front: the air, stars that turn with
/// the night, the way of the sun with the prayers on it, the sun, and hills
/// that end in the colour of the page. By night the way is in front of the
/// hills, since prayer times follow the sun then too.
class SkyPainter extends CustomPainter {
  new({
    required this.frame,
    required this.air,
    required this.arcHeight,
    required this.rightToLeft,
    required this.land,
    required super.repaint,
  });

  final SkyFrame Function() frame;
  final SkyAirRenderer air;
  final double arcHeight;
  final bool rightToLeft;

  /// The colour of the page below.
  final Color land;

  static double _smooth(double from, double to, double x) {
    final t = ((x - from) / (to - from)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final (:sky, :seconds, :span, :at, :black, :scrolled) = frame();
    final isDay = span?.isDay ?? false;
    final isNight = span != null && !isDay;
    final path = SkyPath(
      size: size,
      arcHeight: arcHeight,
      isNight: isNight,
      rightToLeft: rightToLeft,
    );
    double fraction(DateTime time) => span == null
        ? 0
        : (time.difference(span.start).inSeconds /
                  span.end.difference(span.start).inSeconds)
              .clamp(0.0, 1.0);
    final now = fraction(at);
    final height = math.sin(math.pi * now);
    final body = path.at(now);
    final hours = span == null
        ? 0.0
        : at.difference(span.start).inSeconds / 3600;

    // By night the sky still glows where the sun went down, and later where it
    // will come up.
    var (sun, sunPower, warmth) = (body, 0.0, 0.0);
    if (span != null && isDay) {
      sunPower = 0.8 + 0.2 * height;
      warmth = 1 - _smooth(0.02, 0.55, height);
    } else if (span != null) {
      final since = at.difference(span.start).inSeconds / 60;
      final until = span.end.difference(at).inSeconds / 60;
      final isEvening = since < until;
      final below = isEvening ? since : until;
      sun = path.at(isEvening ? 0 : 1).translate(0, 4 + below * 0.7);
      sunPower = 0.8 * math.exp(-below / 24);
      warmth = 1;
    }
    final light = SkyAirRenderer.light(warmth);
    final insets = SkyPath.figureInsets(
      size.width,
      arcHeight,
      isNight: isNight,
    );
    final arcTop = size.height - arcHeight;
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
          : span.start.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay +
                (isDay ? 5000 : 0),
      sun: sun,
      sunPower: sunPower,
      warmth: warmth,
      pole: pole,
      turn: turn,
      header: Rect.fromLTRB(0, 0, size.width, arcTop),
      figure: Rect.fromLTRB(
        insets.left,
        arcTop + insets.top,
        size.width - insets.right,
        size.height - insets.bottom,
      ),
    ));
    if (sky.darkness > 0) {
      _drawStars(canvas, path, pole, turn, sky.darkness, seconds);
      _drawMeteor(canvas, path, sky.darkness, seconds);
    }
    void drawWay() {
      if (span == null) return;
      _drawArc(canvas, path, now);
      _drawSun(canvas, size, body, seconds, black);
      for (final mark in span.marks) {
        _drawMark(canvas, path, fraction(mark.at), now, black);
      }
    }

    if (isDay) drawWay();
    _drawLand(
      canvas,
      path,
      sky,
      sun.dx,
      light.withValues(alpha: sunPower * (0.25 + 0.75 * warmth)),
      scrolled,
    );
    if (isNight) {
      _shadeNames(canvas, path, now);
      drawWay();
    }
    canvas.restore();
  }

  /// The sun has this one colour all day and all night, also under the horizon.
  /// Only the air around it changes.
  static final sunlight = SkyAirRenderer.light(0);

  /// The land where it is cut open.
  static const _ground = Color(0xFF0B0F1F);

  /// A soft shade behind the two names on the horizon, where the first and the
  /// last light would make them hard to read.
  void _shadeNames(Canvas canvas, SkyPath path, double now) {
    for (final end in const [0.0, 1.0]) {
      final from = path.at(end);
      final inwards = from.dx < path.size.width / 2 ? 1 : -1;
      final aside = path.makesWay(end, now);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromPoints(
            from.translate(inwards * aside, -26),
            from.translate(inwards * (aside + 56), -6),
          ),
          const Radius.circular(10),
        ),
        Paint()
          ..color = _ground.withValues(alpha: 0.24)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
    }
  }

  static const _ember = Color(0xFF9A4A12);

  static const _sunRadius = 15.0;
  static const _gapRadius = 26.0;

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
    final gap =
        _gapRadius /
        (path.isNight
            ? path.radiusX * 2
            : math.pi * (path.radiusX + path.radiusY) / 2);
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

  /// The dot of a prayer. In front of the sun it turns dark, or stays light if
  /// the sun is [black]. The way then shows across the sun too, as a dot alone
  /// in the middle would make it look like an eye.
  void _drawMark(
    Canvas canvas,
    SkyPath path,
    double mark,
    double now,
    double black,
  ) {
    final at = path.at(mark);
    final sun = path.at(now);
    final color = mark <= now ? sunlight : Colors.white;
    final onSun = 1 - _smooth(_sunRadius, _gapRadius, (at - sun).distance);
    final ink = Color.lerp(_ground, color, black)!;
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
            ..color = ink.withValues(alpha: 0.7 * onSun),
        )
        ..restore();
    }
    canvas
      ..drawCircle(at, 9, Paint()..color = color.withValues(alpha: 0.2))
      ..drawCircle(at, 4.5 + 1.5 * onSun, Paint()..color = color)
      ..drawCircle(at, 4.5, Paint()..color = ink.withValues(alpha: onSun));
  }

  /// How black the sun should be at [at]. It turns slowly before a forbidden
  /// time and is black from its first minute to its last. At sunrise and
  /// sunset, where the day begins and ends, it turns within that time.
  static double blackness(SkySpan? span, DateTime at) {
    if (span == null) return 0;
    var black = 0.0;
    for (final (:start, :end) in span.forbidden) {
      final since = at.difference(start).inMilliseconds / 60000;
      final until = end.difference(at).inMilliseconds / 60000;
      final rise = start.isAfter(span.start)
          ? _smooth(-12, 0, since)
          : _smooth(0, 4, since);
      final fall = end.isBefore(span.end)
          ? _smooth(-6, 0, until)
          : _smooth(0, 2, until);
      black = math.max(black, math.min(rise, fall));
    }
    return black;
  }

  /// White-hot in the middle, and the same by day and by night. While prayer is
  /// forbidden it glows [black], with a thin edge of light to keep its shape.
  void _drawSun(
    Canvas canvas,
    Size size,
    Offset center,
    double seconds,
    double black,
  ) {
    const radius = _sunRadius;
    final breath =
        math.sin(seconds * 0.8) * 0.5 + math.sin(seconds * 1.9) * 0.2;
    final bloom = radius * (3.1 + 0.22 * breath) + 13 * black;
    // It goes out like an ember; straight to black it would turn grey.
    Color dimmed(Color color) => black < 0.5
        ? Color.lerp(color, _ember, black * 2)!
        : Color.lerp(_ember, Colors.black, black * 2 - 1)!;
    final glow = dimmed(sunlight);
    canvas
      ..save()
      // The land covers no more than this.
      ..clipRect(Rect.fromLTRB(0, 0, size.width, size.height - 1))
      ..drawCircle(
        center,
        bloom,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            bloom,
            [
              glow.withValues(alpha: 0.85 + 0.15 * black),
              glow.withValues(alpha: 0.3 + 0.35 * black),
              glow.withValues(alpha: 0),
            ],
            const [0.25, 0.48, 1],
          ),
      )
      ..restore()
      ..drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [
              for (final white in const [1.0, 0.65, 0.12])
                dimmed(Color.lerp(sunlight, Colors.white, white)!),
            ],
            const [0, 0.6, 1],
          ),
      )
      ..drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = sunlight.withValues(alpha: 0.7 * black),
      );
  }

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

  /// Three ridges with mist between them. The far ones catch the light, and
  /// move less than the page when it scrolls.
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
    // The sun rises and sets in a valley, so the hills never hide it early. By
    // night they close, and names stand in front of them.
    final valleys = path.isNight ? null : SkyPath.margin;
    final far = landPath(
      size,
      horizon + 2 + scrolled * 0.1,
      30,
      1.9,
      valleys: valleys,
    );
    final middle = landPath(
      size,
      horizon + 8 + scrolled * 0.05,
      22,
      3.4,
      valleys: valleys,
    );
    final farColor = Color.lerp(
      sky.horizon,
      sky.top,
      path.isNight ? 0.8 : 0.55,
    )!;
    final mist = Rect.fromLTRB(0, horizon - 16, size.width, horizon + 12);
    canvas
      ..drawPath(far, Paint()..color = farColor)
      ..drawPath(far, shine(0.8))
      ..drawRect(
        mist,
        Paint()
          ..shader = ui.Gradient.linear(mist.topCenter, mist.bottomCenter, [
            sky.horizon.withValues(alpha: 0),
            Color.lerp(
              sky.horizon,
              Colors.white,
              0.22,
            )!.withValues(alpha: path.isNight ? 0.2 : 0.5),
          ]),
      )
      ..drawPath(
        middle,
        Paint()
          ..color = path.isNight
              ? _ground
              : Color.lerp(sky.horizon, land, 0.62)!,
      )
      ..drawPath(middle, shine(0.5))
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
