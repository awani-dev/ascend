import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:ascend/features/prayer_times/presentation/sky_scene.dart';
import 'package:material_ui/material_ui.dart';

/// The sky an alarm will ring under, behind its words. It has the air, stars
/// and hills of home, but stands still and has no way of the sun: a list of
/// alarms has to be read at a glance.
class AlarmSky extends StatefulWidget {
  const new({required this.schedule, required this.at, super.key});

  final PrayerSchedule schedule;
  final DateTime at;

  @override
  State<AlarmSky> createState() => _AlarmSkyState();
}

class _AlarmSkyState extends State<AlarmSky> {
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
      painter: AlarmSkyPainter(
        air: _air,
        sky: Sky.at(widget.schedule, widget.at),
        span: skySpan(widget.schedule, widget.at, (prayer, _) => prayer.name),
        at: widget.at,
        rightToLeft: Directionality.of(context) == TextDirection.rtl,
        repaint: _changes,
      ),
    ),
  );
}

class AlarmSkyPainter extends CustomPainter {
  const new({
    required this.air,
    required this.sky,
    required this.span,
    required this.at,
    required this.rightToLeft,
    super.repaint,
  });

  final SkyAirRenderer air;
  final Sky sky;

  /// Null where the sun does not rise or set.
  final SkySpan? span;
  final DateTime at;
  final bool rightToLeft;

  /// The room for the switch at the end of a card. The light is there, and the
  /// words have the rest.
  static const _switchRoom = 72.0;

  static const _ground = Color(0xFF0B0F1F);

  @override
  void paint(Canvas canvas, Size size) {
    final horizon = size.height - 30;
    final span = this.span;
    final light = span?.lightAt(at);
    final hours = span == null
        ? 0.0
        : at.difference(span.start).inSeconds / 3600;
    // Always at the end of the card, away from the words. Its height tells
    // the time of day.
    final sun = Offset(
      size.width * (rightToLeft ? 0.15 : 0.85),
      light == null
          ? horizon
          : light.below > 0
          ? horizon + 4 + light.below * 0.3
          : horizon - 6 - 60 * light.height,
    );
    // Taller than the card, as the shade that keeps words readable is an oval
    // and would leave the corners bright.
    final words = Rect.fromLTRB(
      rightToLeft ? _switchRoom : 8,
      -size.height / 2,
      size.width - (rightToLeft ? 8 : _switchRoom),
      size.height * 1.5,
    );
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    air.paint(canvas, (
      size: size,
      horizon: horizon,
      sky: sky,
      seconds: 0,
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
    final far = landPath(size, horizon + 4, 22, 1.9);
    final near = landPath(size, horizon + 12, 16, 3.4);
    canvas
      ..drawPath(far, Paint()..color = Color.lerp(sky.horizon, sky.top, 0.8)!)
      ..drawPath(far, shine(0.8))
      ..drawPath(near, Paint()..color = Color.lerp(sky.top, _ground, 0.72)!)
      ..drawPath(near, shine(0.5));
  }

  @override
  bool shouldRepaint(AlarmSkyPainter old) =>
      old.sky != sky || old.at != at || old.rightToLeft != rightToLeft;
}
