import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_scene.dart';
import 'package:ascend/features/prayer_times/presentation/sky_span.dart';
import 'package:material_ui/material_ui.dart';

/// The sky at one moment, behind the words of a card: on home the one of now,
/// on an alarm the one it will ring under. It stands still, so that the words
/// can be read at a glance.
class SkyView extends StatefulWidget {
  const new({
    required this.schedule,
    required this.at,
    this.openSky,
    super.key,
  });

  final PrayerSchedule schedule;
  final DateTime at;

  /// How high the sky without words is, above the land of [land]. The sun
  /// crosses it from its rise to its setting. Null where the words take the
  /// whole card, and the light stays at its end.
  final double? openSky;

  /// How high the land is below an open sky.
  static const land = 52.0;

  /// The thin line between the words and the open sky. Light may reach it.
  static const belowWords = 18.0;

  @override
  State<SkyView> createState() => _SkyViewState();
}

class _SkyViewState extends State<SkyView> {
  final _air = SkyAirRenderer();
  final _changes = ValueNotifier(0);
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    unawaited(
      _air.load().then((_) {
        if (mounted) _changes.value++;
      }),
    );
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _air.forget();
        _changes.value++;
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _changes.dispose();
    _air.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(
      painter: SkyViewPainter(
        air: _air,
        sky: Sky.at(widget.schedule, widget.at),
        span: skySpan(widget.schedule, widget.at),
        at: widget.at,
        openSky: widget.openSky,
        rightToLeft: Directionality.of(context) == TextDirection.rtl,
        repaint: _changes,
      ),
    ),
  );
}

class SkyViewPainter extends CustomPainter {
  const new({
    required this.air,
    required this.sky,
    required this.span,
    required this.at,
    required this.rightToLeft,
    this.openSky,
    super.repaint,
  });

  final SkyAirRenderer air;
  final Sky sky;

  /// Null where the sun does not rise or set.
  final SkySpan? span;
  final DateTime at;
  final bool rightToLeft;
  final double? openSky;

  /// The room for the switch at the end of a card. The light is there, and the
  /// words have the rest.
  static const _switchRoom = 72.0;

  static const _ground = Color(0xFF0B0F1F);

  @override
  void paint(Canvas canvas, Size size) {
    final openSky = this.openSky;
    final horizon = size.height - (openSky == null ? 30 : SkyView.land);
    final span = this.span;
    final light = span?.lightAt(at);
    final hours = span == null
        ? 0.0
        : at.difference(span.start).inSeconds / 3600;
    // Beside words it is always at the end of the card, and only its height
    // tells the time of day.
    final across = openSky == null || span == null
        ? 0.85
        : 0.08 + 0.84 * span.dayShare(at);
    final sun = Offset(
      size.width * (rightToLeft ? 1 - across : across),
      light == null
          ? horizon
          : light.below > 0
          ? horizon + 4 + light.below * 0.3
          : openSky == null
          ? horizon - 6 - 60 * light.height
          : horizon - 7 - (openSky - 13) * light.height,
    );
    // Taller than the card, as the shade that keeps words readable is an oval
    // and would leave the corners bright.
    final words = openSky == null
        ? Rect.fromLTRB(
            rightToLeft ? _switchRoom : 8,
            -size.height / 2,
            size.width - (rightToLeft ? 8 : _switchRoom),
            size.height * 1.5,
          )
        : Rect.fromLTRB(
            -size.width / 2,
            0,
            size.width * 1.5,
            horizon - openSky - SkyView.belowWords,
          );
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    air.paint(canvas, (
      size: size,
      horizon: horizon,
      sky: sky,
      glare: openSky == null ? 0 : 1,
      hours: hours,
      seed: at.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay,
      sun: sun,
      sunPower: light?.power ?? 0,
      warmth: light?.warmth ?? 0,
      pole: Offset(size.width / 2, size.height * 1.8),
      turn: hours * math.pi / 12 * (rightToLeft ? -1 : 1),
      // There is no bar at the top.
      header: Rect.fromLTRB(0, -80, size.width, -70),
      figure: words,
    ));
    _drawStars(canvas, size.width, horizon, words);
    if (openSky != null && light != null && light.below == 0) {
      // Near the horizon it looks larger.
      paintSun(canvas, sun, 9 + 2 * light.warmth, light.warmth);
    }
    _drawLand(canvas, size, horizon, sun.dx, light);
    canvas.restore();
  }

  void _drawStars(Canvas canvas, double width, double horizon, Rect words) {
    final darkness = sky.darkness;
    if (darkness == 0) return;
    // Other stars for each hour.
    final random = math.Random(
      at.millisecondsSinceEpoch ~/ Duration.millisecondsPerHour,
    );
    for (var i = 0; i < 110; i++) {
      final star = Offset(
        random.nextDouble() * width,
        random.nextDouble() * horizon * 0.95,
      );
      // A few are bright and most are faint.
      final bright = math.pow(random.nextDouble(), 4).toDouble();
      canvas.drawCircle(
        star,
        0.5 + 0.9 * bright,
        Paint()
          ..color = Colors.white.withValues(
            alpha:
                darkness *
                (0.3 + 0.5 * bright) *
                // Fainter behind the words, where they look like dust.
                (words.contains(star) ? 0.5 : 1),
          ),
      );
    }
  }

  /// Two ridges that catch the light, as on home.
  void _drawLand(
    Canvas canvas,
    Size size,
    double horizon,
    double lightX,
    SunLight? light,
  ) {
    final warmth = light?.warmth ?? 0;
    final color = SkyAirRenderer.light(warmth);
    final strength = (light?.power ?? 0) * (0.25 + 0.75 * warmth);
    Paint shine(double share) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = ui.Gradient.radial(
        Offset(lightX, horizon),
        size.width * 0.42,
        [color.withValues(alpha: strength * share), color.withValues(alpha: 0)],
      );
    // Lower below an open sky, or the sun would hide behind them all morning.
    final height = openSky == null ? 22.0 : 13.0;
    final far = landPath(size, horizon + 4, height, 1.9);
    final near = landPath(size, horizon + 12, height * 0.72, 3.4);
    canvas
      ..drawPath(far, Paint()..color = Color.lerp(sky.horizon, sky.top, 0.8)!)
      ..drawPath(far, shine(0.8))
      ..drawPath(near, Paint()..color = Color.lerp(sky.top, _ground, 0.72)!)
      ..drawPath(near, shine(0.5));
  }

  @override
  bool shouldRepaint(SkyViewPainter old) =>
      old.sky != sky ||
      old.at != at ||
      old.rightToLeft != rightToLeft ||
      old.openSky != openSky;
}
