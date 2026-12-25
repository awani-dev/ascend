import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_painter.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The sky at the top of home, alive behind its text. When it appears, the day
/// or night so far passes by until now. Dragging along the arc shows other
/// moments through [onPreview], with the clouds and stars of those hours.
/// Letting go returns to now.
class SkyStage extends StatefulWidget {
  const new({
    required this.span,
    required this.now,
    required this.preview,
    required this.onPreview,
    required this.skyAt,
    required this.spoken,
    required this.bar,
    required this.title,
    required this.figure,
    super.key,
  });

  /// How much of the bar each side has in a low window, where the title stands
  /// between them.
  static const lowBarSide = 0.3;

  final SkySpan? span;
  final DateTime now;
  final DateTime? preview;
  final ValueChanged<DateTime?> onPreview;
  final Sky Function(DateTime at) skyAt;

  /// What a screen reader says in place of [title] and [figure].
  final String spoken;
  final Widget bar;
  final Widget title;

  /// The countdown, under the arc.
  final Widget figure;

  @override
  State<SkyStage> createState() => _SkyStageState();
}

class _SkyStageState extends State<SkyStage> with TickerProviderStateMixin {
  static const _openingTime = Duration(milliseconds: 2400);

  /// Clouds need no more than this, and the battery lasts longer.
  static const _framesPerSecond = 30;

  final _air = SkyAirRenderer();
  final _seconds = ValueNotifier<double>(0);
  Timer? _windTimer;
  late final AppLifecycleListener _lifecycle;
  bool _isInFront = true;

  /// Whether the phone asks for less motion, and the speed picked in settings.
  bool _isStill = false;
  double _speed = 1;

  /// Passes the hours from [_from] to now.
  late final _travel = AnimationController(vsync: this, duration: _openingTime);
  DateTime? _from;

  /// Takes the sun back to now after a drag.
  late final _return = AnimationController(vsync: this, duration: Motion.long)
    ..addListener(_stepBack);
  DateTime? _released;

  ScrollPosition? _scroll;
  ValueListenable<TickerModeData>? _tickerMode;
  (DateTime, Sky)? _lastSky;

  /// How black the sun is now, and when it was that in [_seconds].
  double? _black;
  double _blackAt = 0;

  @override
  void initState() {
    super.initState();
    _from = widget.span?.start;
    unawaited(
      _air.load().then((_) {
        if (mounted) _seconds.value += 0.001;
      }),
    );
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _isInFront = state == AppLifecycleState.resumed;
        if (_isInFront) _air.forget();
        _updateWind();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tickerMode = TickerMode.getValuesNotifier(context);
    if (tickerMode != _tickerMode) {
      _tickerMode?.removeListener(_updateWind);
      _tickerMode = tickerMode..addListener(_updateWind);
    }
    final scroll = Scrollable.maybeOf(context)?.position;
    if (scroll != _scroll) {
      _scroll?.removeListener(_updateWind);
      _scroll = scroll?..addListener(_updateWind);
    }
    _isStill = MediaQuery.disableAnimationsOf(context);
    _speed = MotionSpeed.of(context) / 100;
    _travel.duration = Motion.of(context, _openingTime);
    _return.duration = Motion.of(context, Motion.long);
    if (_isStill) {
      _travel.value = 1;
    } else if (_travel.value == 0) {
      _travel.forward();
    }
    _updateWind();
  }

  @override
  void didUpdateWidget(SkyStage old) {
    super.didUpdateWidget(old);
    _lastSky = null;
    if (widget.preview != null || old.preview != null) return;
    // Back after a while: the time in between passes by.
    if (widget.now.difference(old.now).abs() > const Duration(minutes: 2) &&
        !_isStill) {
      _from = old.span?.start == widget.span?.start
          ? old.now
          : widget.span?.start;
      _travel.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _windTimer?.cancel();
    _tickerMode?.removeListener(_updateWind);
    _scroll?.removeListener(_updateWind);
    _lifecycle.dispose();
    _travel.dispose();
    _return.dispose();
    _seconds.dispose();
    _air.dispose();
    super.dispose();
  }

  double get _scrolled {
    final scroll = _scroll;
    return scroll != null && scroll.hasPixels ? math.max(0, scroll.pixels) : 0;
  }

  /// Runs the wind only while someone can see it.
  void _updateWind() {
    final scrolled = _scrolled;
    final box = scrolled > 0 ? context.findRenderObject() : null;
    final hasLeft =
        box is RenderBox && box.hasSize && scrolled >= box.size.height;
    final runs =
        _isInFront &&
        !hasLeft &&
        !_isStill &&
        (_tickerMode?.value.enabled ?? true);
    if (!runs) {
      _windTimer?.cancel();
      _windTimer = null;
      return;
    }
    _windTimer ??= Timer.periodic(
      const Duration(milliseconds: 1000 ~/ _framesPerSecond),
      (_) => _seconds.value += _speed / _framesPerSecond,
    );
  }

  SkyFrame _frame() {
    var at = widget.preview ?? widget.now;
    if (_from case final from?
        when widget.preview == null && _travel.value < 1) {
      final t = Curves.easeInOutCubic.transform(_travel.value);
      at = from.add(widget.now.difference(from) * t);
    }
    final sky = switch (_lastSky) {
      (final time, final sky) when time == at => sky,
      _ => widget.skyAt(at),
    };
    _lastSky = (at, sky);
    return (
      sky: sky,
      seconds: _seconds.value,
      span: widget.span,
      at: at,
      black: _blacken(SkyPainter.blackness(widget.span, at)),
      scrolled: _scrolled,
    );
  }

  /// Follows [target] in about a second, so that the colour never jumps, not
  /// even under a quick finger.
  double _blacken(double target) {
    final passed = _seconds.value - _blackAt;
    _blackAt = _seconds.value;
    final before = _black;
    return _black = before == null || _windTimer == null
        ? target
        : before + (target - before) * (1 - math.exp(-3.5 * passed / _speed));
  }

  void _drag(double x, SkyPath path, SkySpan span) {
    _return.stop();
    final at = span.start.add(
      span.end.difference(span.start) * path.fractionAt(x),
    );
    // A tick under the finger each time the sun passes a prayer.
    final before = widget.preview ?? widget.now;
    if (span.marks.any(
      (mark) => mark.at.isAfter(before) != mark.at.isAfter(at),
    )) {
      unawaited(HapticFeedback.selectionClick());
    }
    widget.onPreview(at);
  }

  void _release() {
    _released = widget.preview;
    if (_released == null) return;
    if (_isStill) {
      widget.onPreview(null);
    } else {
      _return.forward(from: 0);
    }
  }

  void _stepBack() {
    final from = _released;
    if (from == null) return;
    final t = Curves.easeInOutCubic.transform(_return.value);
    widget.onPreview(t == 1 ? null : from.add(widget.now.difference(from) * t));
  }

  @override
  Widget build(BuildContext context) {
    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    final isLow = isLowWindow(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final span = widget.span;
        final arcHeight = SkyPath.heightFor(context, width);
        final path = SkyPath(
          size: Size(width, arcHeight),
          arcHeight: arcHeight,
          isNight: span != null && !span.isDay,
          rightToLeft: rightToLeft,
        );
        return Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: SkyPainter(
                    frame: _frame,
                    air: _air,
                    arcHeight: arcHeight,
                    rightToLeft: rightToLeft,
                    land: Theme.of(context).colorScheme.surface,
                    repaint: Listenable.merge([_seconds, _travel, _scroll]),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                if (isLow)
                  // Between the place and the buttons, where nothing else is.
                  Stack(
                    children: [
                      widget.bar,
                      Positioned(
                        bottom: 0,
                        left: width * SkyStage.lowBarSide,
                        right: width * SkyStage.lowBarSide,
                        height: kToolbarHeight,
                        child: ExcludeSemantics(
                          child: IgnorePointer(
                            child: Center(child: widget.title),
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  widget.bar,
                Semantics(
                  container: true,
                  excludeSemantics: true,
                  label: widget.spoken,
                  child: Column(
                    children: [
                      if (!isLow) widget.title,
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onHorizontalDragUpdate: span == null
                            ? null
                            : (details) =>
                                  _drag(details.localPosition.dx, path, span),
                        onHorizontalDragEnd: (_) => _release(),
                        onHorizontalDragCancel: _release,
                        child: SizedBox(
                          width: width,
                          height: arcHeight,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Padding(
                                  padding: SkyPath.figureInsets(
                                    width,
                                    arcHeight,
                                    isNight: path.isNight,
                                  ),
                                  child: widget.figure,
                                ),
                              ),
                              if (path.isNight)
                                for (final mark in span!.marks)
                                  _MarkName(
                                    mark: mark,
                                    now: widget.preview ?? widget.now,
                                    span: span,
                                    path: path,
                                  ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// The name of a prayer on the way of the sun by night. At the ends it stands
/// over the horizon. Between them it stands under its dot, on the outer side,
/// where two names can never meet.
class _MarkName extends StatelessWidget {
  const new({
    required this.mark,
    required this.now,
    required this.span,
    required this.path,
  });

  final ({DateTime at, String name}) mark;
  final DateTime now;
  final SkySpan span;
  final SkyPath path;

  @override
  Widget build(BuildContext context) {
    double fraction(DateTime time) =>
        time.difference(span.start).inSeconds /
        span.end.difference(span.start).inSeconds;
    final t = fraction(mark.at);
    final at = path.at(t);
    final aside = path.makesWay(t, fraction(now).clamp(0, 1));
    final isOnHorizon = t <= 0 || t >= 1;
    // Names on the horizon run inwards, and the others outwards.
    final startsAtDot = (t < 0.5) == isOnHorizon;
    final isLeft = startsAtDot != path.rightToLeft;
    final text = Text(
      mark.name,
      maxLines: 1,
      // The same names stand in the list below, in the size the user picked.
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: Sky.foreground),
    );
    final side = isOnHorizon ? aside - 4 : 0;
    return AnimatedPositioned(
      duration: Motion.of(context, Motion.short),
      left: isLeft ? at.dx + side : null,
      right: isLeft ? null : path.size.width - at.dx + side,
      top: isOnHorizon ? null : at.dy + 8 + aside,
      bottom: isOnHorizon ? path.size.height - at.dy + 8 : null,
      child: text,
    );
  }
}
