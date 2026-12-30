import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_air.dart';
import 'package:ascend/features/prayer_times/presentation/sky_names.dart';
import 'package:ascend/features/prayer_times/presentation/sky_painter.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The sky at the top of home, alive behind its text. When it appears, the day
/// so far passes by until now. Dragging along the way of the sun shows other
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
    required this.figure,
    super.key,
  });

  final SkySpan? span;
  final DateTime now;
  final DateTime? preview;
  final ValueChanged<DateTime?> onPreview;
  final Sky Function(DateTime at) skyAt;

  /// What a screen reader says in place of [figure].
  final String spoken;
  final Widget bar;

  /// The countdown, over the way of the sun.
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
      scrolled: _scrolled,
    );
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final span = widget.span;
        final heights = SkyPath.heightsFor(
          context,
          width,
          room:
              constraints.maxHeight -
              MediaQuery.paddingOf(context).top -
              SkyPath.barHeight,
        );
        final path = SkyPath.of(
          span,
          size: Size(width, heights.way),
          height: heights.way,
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
                    wayHeight: heights.way,
                    figureHeight: heights.figure,
                    rightToLeft: rightToLeft,
                    land: Theme.of(context).colorScheme.surface,
                    repaint: Listenable.merge([_seconds, _travel, _scroll]),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                widget.bar,
                Semantics(
                  container: true,
                  excludeSemantics: true,
                  label: widget.spoken,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: span == null
                        ? null
                        : (details) =>
                              _drag(details.localPosition.dx, path, span),
                    onHorizontalDragEnd: (_) => _release(),
                    onHorizontalDragCancel: _release,
                    child: Column(
                      children: [
                        SizedBox(
                          width: width * (1 - 2 * SkyPainter.figureMargin),
                          height: heights.figure,
                          child: widget.figure,
                        ),
                        SizedBox(
                          width: width,
                          height: heights.way,
                          child: span == null
                              ? null
                              : _Names(
                                  span: span,
                                  now: widget.preview ?? widget.now,
                                  path: path,
                                ),
                        ),
                      ],
                    ),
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

/// The names of the prayers along the way of the sun.
class _Names extends StatelessWidget {
  const new({required this.span, required this.now, required this.path});

  final SkySpan span;
  final DateTime now;
  final SkyPath path;

  @override
  Widget build(BuildContext context) {
    // The same names stand in the list below, in the size the user picked.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    final style = Theme.of(context).textTheme.labelMedium
        ?.copyWith(color: Sky.foreground, shadows: skyNameShadows);
    Size sizeOf(String name) {
      final painter = TextPainter(
        text: TextSpan(text: name, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        locale: Localizations.maybeLocaleOf(context),
        maxLines: 1,
      )..layout();
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final names = [
      for (final mark in span.marks)
        (at: span.fraction(mark.at) % 1, name: mark.name),
      if (span.duha case (:final start, :final end, :final name))
        (at: (span.fraction(start) + span.fraction(end)) / 2, name: name),
    ];
    final places = placeSkyNames(
      path,
      marks: [for (final name in names) name.at],
      sizes: [for (final name in names) sizeOf(name.name)],
      now: span.fraction(now).clamp(0, 1),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final (index, place) in places.indexed)
          if (place != null)
            AnimatedPositioned(
              key: ValueKey(index),
              duration: Motion.of(context, Motion.short),
              left: place.left,
              top: place.top,
              child: Text(
                names[index].name,
                maxLines: 1,
                softWrap: false,
                textScaler: scaler,
                style: style,
              ),
            ),
      ],
    );
  }
}
