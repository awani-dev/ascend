import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// The animation speed the user picked, as a percentage.
class MotionSpeed extends InheritedWidget {
  const new({required this.percent, required super.child, super.key});

  final int percent;

  static int of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MotionSpeed>()?.percent ?? 100;

  @override
  bool updateShouldNotify(MotionSpeed old) => old.percent != percent;
}

/// Shared animation timing. Everything is instant when the user has asked the
/// system to reduce motion.
abstract final class Motion {
  static const short = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 280);
  static const long = Duration(milliseconds: 450);

  /// The springs of Material 3 Expressive. This one is for colours and fading.
  static const Curve curve = _Spring(Springs.expressiveDefaultEffects, 0.28);

  /// For what moves or changes its size, over [long]. It goes a little too far
  /// and settles.
  static const Curve spring = _Spring(Springs.expressiveDefaultSpatial, 0.45);

  /// The same for small things, such as buttons and corners.
  static const Curve fastSpring = _Spring(Springs.expressiveFastSpatial, 0.45);

  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : duration * (100 / MotionSpeed.of(context));
}

/// A spring as a curve, so that the durations stay those the user picked.
class _Spring extends Curve {
  const new(this.spring, this.seconds);

  final SpringDescription spring;

  /// How long it takes at the usual speed.
  final double seconds;

  @override
  double transformInternal(double t) =>
      SpringSimulation(spring, 0, 1, 0).x(t * seconds);
}

/// Eases to the new size of [child]. [AnimatedSize] fails with a zero duration,
/// so it is left out when motion is reduced.
///
/// What changes its size out of sight, such as another tab after the choice of
/// a font, has the new one as soon as it is seen again. [AnimatedSize] would
/// still have the old one then, and cut the child off.
class EaseSize extends StatefulWidget {
  const new({
    required this.child,
    required this.alignment,
    this.duration = Motion.long,
    this.curve = Motion.curve,
    super.key,
  });

  final Widget child;
  final AlignmentGeometry alignment;
  final Duration duration;
  final Curve curve;

  @override
  State<EaseSize> createState() => _EaseSizeState();
}

class _EaseSizeState extends State<EaseSize> {
  /// Keeps the state of the child when what is around it begins anew.
  final _child = GlobalKey();

  var _isSeen = true;
  var _timesSeen = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isSeen = TickerMode.valuesOf(context).enabled;
    if (isSeen && !_isSeen) _timesSeen++;
    _isSeen = isSeen;
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _child, child: widget.child);
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedSize(
      key: ValueKey(_timesSeen),
      duration: Motion.of(context, widget.duration),
      curve: widget.curve,
      alignment: widget.alignment,
      child: child,
    );
  }
}

/// Cross-fades when the key of [child] changes, and eases to its new size.
class FadeSwitcher extends StatelessWidget {
  const new({
    required this.child,
    this.alignment = AlignmentDirectional.topStart,
    super.key,
  });

  final Widget child;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => EaseSize(
    alignment: alignment,
    child: AnimatedSwitcher(
      duration: Motion.of(context, Motion.medium),
      switchInCurve: Motion.curve,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: alignment,
        children: [
          // Only the new child sets the size, so the old one cannot stretch it.
          for (final child in previous)
            Positioned.fill(
              child: ClipRect(
                child: OverflowBox(
                  alignment: alignment,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: ExcludeSemantics(child: child),
                ),
              ),
            ),
          ?current,
        ],
      ),
      child: child,
    ),
  );
}

/// Slides between pages of time, such as days or months. [forward] is the
/// direction of travel; it is mirrored for right-to-left languages.
class SlideSwitcher extends StatelessWidget {
  const new({required this.child, required this.forward, super.key});

  /// Must have a key that identifies the page.
  final Widget child;
  final bool forward;

  @override
  Widget build(BuildContext context) {
    final rightToLeft = Directionality.of(context) == TextDirection.rtl;
    final side = forward == rightToLeft ? -1.0 : 1.0;
    return ClipRect(
      child: AnimatedSwitcher(
        duration: Motion.of(context, Motion.long),
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          children: [
            for (final child in previous) ExcludeSemantics(child: child),
            ?current,
          ],
        ),
        transitionBuilder: (page, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween(
              begin: Offset(
                page.key == child.key ? side * 0.2 : side * -0.2,
                0,
              ),
              end: Offset.zero,
            ).chain(CurveTween(curve: Motion.spring)).animate(animation),
            child: page,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Fades and lifts [child] into place once, when it first appears. A higher
/// [order] starts slightly later.
class Entrance extends StatelessWidget {
  const new({required this.child, this.order = 0, super.key});

  final Widget child;
  final int order;

  @override
  Widget build(BuildContext context) {
    final start = (order * 0.12).clamp(0.0, 0.5);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.of(context, Motion.long),
      curve: Interval(start, 1, curve: Motion.curve),
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 16 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Fades [child] in again each time [index] changes, for tab switches.
class TabFade extends StatefulWidget {
  const new({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  State<TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<TabFade> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: Motion.medium,
    value: 1,
  );
  late final _animation = CurvedAnimation(
    parent: _controller,
    curve: Motion.curve,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = Motion.of(context, Motion.long);
  }

  @override
  void didUpdateWidget(TabFade old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _animation,
    child: ScaleTransition(
      scale: Tween<double>(begin: 0.98, end: 1).animate(_animation),
      child: widget.child,
    ),
  );
}
