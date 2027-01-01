import 'dart:math' as math;

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/presentation/accent_wheel.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// All accents around a ring, with the chosen one in the middle. A tap or a
/// turn along the ring picks another. The handle parts the ring like that of
/// Material's slider, and gets thinner while it is held.
class HueRing extends StatefulWidget {
  const new({required this.position, required this.onChanged, super.key});

  /// Where on the [AccentWheel] it is.
  final int position;
  final ValueChanged<int> onChanged;

  static const size = 248.0;

  /// From the middle to the middle of the line.
  static const radius = 100.0;
  static const width = 28.0;

  /// A quarter more than the line on both sides, for the finger.
  static bool isOnRing(Offset at) =>
      ((at - const Offset(size / 2, size / 2)).distance - radius).abs() <=
      size / 2 - radius;

  /// The red of the start is at the top.
  static double angleOf(int position) =>
      position / AccentWheel.seeds.length * 2 * math.pi - math.pi / 2;

  @override
  State<HueRing> createState() => _HueRingState();
}

class _HueRingState extends State<HueRing> {
  var _isHeld = false;
  var _isFocused = false;

  void _step(int by) =>
      widget.onChanged((widget.position + by) % AccentWheel.seeds.length);

  void _pick(Offset at) {
    final count = AccentWheel.seeds.length;
    final way = at - const Offset(HueRing.size / 2, HueRing.size / 2);
    final turn = (way.direction + math.pi / 2) / (2 * math.pi);
    final position = (turn * count).round() % count;
    if (position != widget.position) widget.onChanged(position);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final by = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight || LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowLeft || LogicalKeyboardKey.arrowDown => -1,
      _ => null,
    };
    if (by == null) return KeyEventResult.ignored;
    _step(by);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final count = AccentWheel.seeds.length;
    final name = AccentWheel.nameOf(widget.position, l10n);
    String spoken(int by) {
      final position = (widget.position + by) % count;
      return '${AccentWheel.nameOf(position, l10n)} ${position + 1}';
    }

    return Semantics(
      slider: true,
      label: l10n.accentColor,
      value: spoken(0),
      increasedValue: spoken(1),
      decreasedValue: spoken(-1),
      onIncrease: () => _step(1),
      onDecrease: () => _step(-1),
      excludeSemantics: true,
      child: Focus(
        onKeyEvent: _onKey,
        onFocusChange: (isFocused) => setState(() => _isFocused = isFocused),
        child: RawGestureDetector(
          // The sheet would move with the finger otherwise.
          gestures: {
            _RingRecognizer:
                GestureRecognizerFactoryWithHandlers<_RingRecognizer>(
                  _RingRecognizer.new,
                  (_) {},
                ),
          },
          child: Listener(
            onPointerDown: (event) {
              if (!HueRing.isOnRing(event.localPosition)) return;
              setState(() => _isHeld = true);
              _pick(event.localPosition);
            },
            onPointerMove: (event) {
              if (_isHeld) _pick(event.localPosition);
            },
            onPointerUp: (_) => setState(() => _isHeld = false),
            onPointerCancel: (_) => setState(() => _isHeld = false),
            behavior: HitTestBehavior.opaque,
            child: CustomPaint(
              size: const Size.square(HueRing.size),
              painter: _RingPainter(
                colors: AccentWheel.shown(theme.brightness),
                angle: HueRing.angleOf(widget.position),
                handle: colors.primary,
                handleWidth: _isFocused
                    ? 8
                    : _isHeld
                    ? 2
                    : 4,
              ),
              child: SizedBox.square(
                dimension: HueRing.size,
                child: Center(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // It turns with the handle.
                      Transform.rotate(
                        angle: HueRing.angleOf(widget.position) * 2,
                        child: Container(
                          width: 136,
                          height: 136,
                          decoration: ShapeDecoration(
                            color: colors.primary,
                            shape: MaterialShapeBorder(
                              shape: MaterialShapes.cookie9Sided,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 100,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name,
                            style: titleStyle(theme.textTheme.titleLarge)
                                ?.copyWith(color: colors.onPrimary),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps a touch that begins on the ring for it, and leaves all others.
class _RingRecognizer extends EagerGestureRecognizer {
  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      HueRing.isOnRing(event.localPosition) && super.isPointerAllowed(event);
}

class _RingPainter extends CustomPainter {
  const new({
    required this.colors,
    required this.angle,
    required this.handle,
    required this.handleWidth,
  });

  final List<Color> colors;
  final double angle;
  final Color handle;
  final double handleWidth;

  /// Between the ring and the handle, as in Material's slider.
  static const _gap = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final ring = Rect.fromCircle(center: center, radius: HueRing.radius);
    const line = HueRing.width;
    // The ends are round, which makes them longer.
    final free = (_gap + handleWidth / 2 + line / 2) / HueRing.radius;
    canvas
      ..drawArc(
        ring,
        angle + free,
        2 * (math.pi - free),
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = line
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            colors: [...colors, colors.first],
            transform: const GradientRotation(-math.pi / 2),
          ).createShader(ring),
      )
      ..drawLine(
        center + Offset.fromDirection(angle, HueRing.radius - 22),
        center + Offset.fromDirection(angle, HueRing.radius + 22),
        Paint()
          ..color = handle
          ..strokeWidth = handleWidth
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.angle != angle ||
      old.handle != handle ||
      old.handleWidth != handleWidth ||
      old.colors != colors;
}
