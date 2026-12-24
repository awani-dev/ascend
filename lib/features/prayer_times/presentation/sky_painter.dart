import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:material_ui/material_ui.dart';

/// The stretch of day or night that contains now.
typedef SkySpan = ({
  DateTime start,
  DateTime end,
  bool isDay,

  /// Prayers from [start] to [end]. By night they are named.
  List<({DateTime at, String name})> marks,

  /// When voluntary prayers are forbidden, by day.
  List<({DateTime start, DateTime end})> forbidden,
});

/// The way of the sun: over the land by day, and under it by night. The lowest
/// [arcHeight] of the scene is its room; the title is above that.
class SkyPath {
  const new({
    required this.size,
    required this.arcHeight,
    required this.isNight,
    required this.rightToLeft,
  });

  final Size size;
  final double arcHeight;
  final bool isNight;
  final bool rightToLeft;

  static const margin = 40.0;

  static double heightFor(BuildContext context, double width) =>
      [
        width * 0.47,
        240.0,
        // Leaves room for the rest when the phone lies on its side.
        MediaQuery.sizeOf(context).height * 0.4,
      ].reduce(math.min) +
      26;

  /// The land under the horizon. By night it is cut open to show the sun.
  static double landHeight(double arcHeight, {required bool isNight}) =>
      isNight ? math.min(100, arcHeight * 0.45) : 26;

  /// The countdown's room: under the arc by day, in the open sky by night.
  static EdgeInsets figureInsets(
    double width,
    double arcHeight, {
    required bool isNight,
  }) => EdgeInsets.fromLTRB(
    width * 0.2,
    isNight ? 4 : arcHeight * 0.38,
    width * 0.2,
    landHeight(arcHeight, isNight: isNight) + (isNight ? 26 : 14),
  );

  double get horizon => size.height - landHeight(arcHeight, isNight: isNight);
  double get radiusX => size.width / 2 - margin;
  double get radiusY => arcHeight - 26 - margin;

  /// How far under the horizon the sun is in the middle of the night.
  double get depth => (size.height - horizon) * 0.56;

  Offset at(double t) {
    final side = rightToLeft ? -1 : 1;
    final middle = size.width / 2;
    return isNight
        ? Offset(
            middle + radiusX * (2 * t - 1) * side,
            horizon + depth * 4 * t * (1 - t),
          )
        : Offset(
            middle - radiusX * math.cos(math.pi * t) * side,
            horizon - radiusY * math.sin(math.pi * t),
          );
  }

  /// Where on the way, from 0 to 1, something at [x] is.
  double fractionAt(double x) {
    final across =
        ((x - size.width / 2) / radiusX).clamp(-1.0, 1.0) *
        (rightToLeft ? -1 : 1);
    return isNight ? (across + 1) / 2 : math.acos(-across) / math.pi;
  }

  /// The line of the way between two fractions.
  Path between(double from, double to) {
    const steps = 48;
    final line = Path();
    for (var i = 0; i <= steps; i++) {
      final Offset(:dx, :dy) = at(from + (to - from) * i / steps);
      i == 0 ? line.moveTo(dx, dy) : line.lineTo(dx, dy);
    }
    return line;
  }
}

/// One instant of the scene.

typedef SkyFrame = ({
  Sky sky,

  /// Seconds of wind and twinkling since the page opened.
  double seconds,

  /// Null where the sun does not rise or set.
  SkySpan? span,
  DateTime at,

  /// How far the page has scrolled.
  double scrolled,
});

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
  final SkyAir air;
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
    final (:sky, :seconds, :span, :at, :scrolled) = frame();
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
    final light = SkyAir.light(warmth);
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
      _drawWay(canvas, path, now, [
        for (final mark in span.marks) fraction(mark.at),
      ], isDay ? light : nightSun);
      _drawSun(canvas, body, light, warmth, seconds, isNight: isNight);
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
    if (isNight) drawWay();
    if (span != null) {
      _drawForbidden(
        canvas,
        path,
        body,
        now,
        [for (final mark in span.marks) fraction(mark.at)],
        [
          for (final time in span.forbidden)
            (from: fraction(time.start), to: fraction(time.end)),
        ],
      );
    }
    canvas.restore();
  }

  /// The sun under the horizon: seen in the mind, so it lights up nothing.
  static const nightSun = Color(0xFFFFC76A);

  /// The land where it is cut open.
  static const _ground = Color(0xFF0B0F1F);

  /// The times when prayer is forbidden, here and in their list.
  static const forbiddenBand = Color(0xFFD32F2F);

  static const _gapRadius = 26.0;

  /// The way so far, brighter towards the sun, and the way to go.
  void _drawWay(
    Canvas canvas,
    SkyPath path,
    double now,
    List<double> marks,
    Color light,
  ) {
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
    for (final mark in marks) {
      if ((mark - now).abs() < gap) continue;
      final at = path.at(mark);
      final hasPassed = mark <= now;
      canvas
        ..drawCircle(
          at,
          9,
          Paint()
            ..color = (hasPassed ? light : Colors.white).withValues(alpha: 0.2),
        )
        ..drawCircle(
          at,
          4.5,
          Paint()..color = hasPassed ? light : Colors.white,
        );
    }
  }

  /// Bands where prayer is forbidden, in front of the land that hides the ends
  /// of the way. While the sun covers one, a ring around the sun stands for it.
  void _drawForbidden(
    Canvas canvas,
    SkyPath path,
    Offset body,
    double now,
    List<double> marks,
    List<({double from, double to})> times,
  ) {
    if (times.isEmpty) return;
    // The outline keeps it clear on every sky, in any colour vision.
    void draw(Path line, {double scale = 1}) {
      for (final (color, width) in [
        (Colors.white, 9.0),
        (forbiddenBand, 5.5),
      ]) {
        canvas.drawPath(
          line,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeWidth = width * scale
            ..color = color,
        );
      }
    }

    if (times.any((time) => time.from <= now && now < time.to)) {
      draw(
        Path()..addOval(Rect.fromCircle(center: body, radius: 24)),
        scale: 0.7,
      );
    }
    final length = math.pi * (path.radiusX + path.radiusY) / 2;
    // The shortest band that is still easy to see, about twenty minutes, and
    // the room of a prayer's dot.
    final shortest = 14 / length;
    final dot = 11 / length;
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & path.size)
          ..addOval(Rect.fromCircle(center: body, radius: 21)),
      );
    for (var (:from, :to) in times) {
      if (from <= now && now < to) continue;
      if (marks.any((mark) => (mark - to).abs() < dot)) to -= dot;
      if (to - from < shortest) {
        from == 0 ? to = shortest : from = to - shortest;
      }
      draw(path.between(from, to));
    }
    canvas.restore();
  }

  /// White-hot in the middle. Near the horizon it grows, reddens and flattens,
  /// as the thick air there does to it.
  void _drawSun(
    Canvas canvas,
    Offset center,
    Color light,
    double warmth,
    double seconds, {
    required bool isNight,
  }) {
    if (isNight) {
      canvas
        ..drawCircle(
          center,
          22,
          Paint()..color = nightSun.withValues(alpha: 0.2),
        )
        ..drawCircle(center, 10, Paint()..color = nightSun);
      return;
    }
    final breath =
        math.sin(seconds * 0.8) * 0.5 + math.sin(seconds * 1.9) * 0.2;
    final radius = 13 + 6 * warmth;
    final bloom = radius * (3.1 + 0.22 * breath);
    canvas
      ..drawCircle(
        center,
        bloom,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            bloom,
            [
              light.withValues(alpha: 0.85),
              light.withValues(alpha: 0.3),
              light.withValues(alpha: 0),
            ],
            const [0.25, 0.48, 1],
          ),
      )
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(1, 1 - 0.09 * warmth)
      ..drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            Offset.zero,
            radius,
            [
              Color.lerp(Colors.white, const Color(0xFFFFF1D6), warmth)!,
              Color.lerp(Colors.white, light, 0.35 + 0.3 * warmth)!,
              Color.lerp(light, Colors.white, 0.12)!,
            ],
            const [0, 0.6, 1],
          ),
      )
      ..restore();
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
