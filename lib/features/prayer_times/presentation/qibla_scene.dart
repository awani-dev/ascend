import 'package:ascend/core/angles.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_compass.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_scene_painter.dart';
import 'package:ascend/features/prayer_times/presentation/scene_tones.dart';
import 'package:material_ui/material_ui.dart';

/// The world ahead of the phone: the ground, a path from the user's feet to the
/// Kaaba, and the Kaaba where it stands. Turning the phone turns the world. The
/// mark in the middle is where the phone points.
class QiblaScene extends StatelessWidget {
  const new({
    required this.heading,
    required this.bearing,
    required this.state,
    required this.horizon,
    required this.north,
    super.key,
  });

  final SmoothHeading heading;

  /// Degrees from north to the Qibla.
  final double bearing;
  final QiblaState state;

  /// How far down the horizon is.
  final double horizon;

  /// The letter for north.
  final String north;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDirection = switch (state) {
      QiblaState.approximate || QiblaState.turning || QiblaState.facing => true,
      _ => false,
    };
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<Offset>(
          // How far the direction has appeared, and how far it is confirmed.
          tween: Tween(
            end: Offset(
              state == QiblaState.approximate
                  ? 0.45
                  : hasDirection
                  ? 1
                  : 0,
              state == QiblaState.facing ? 1 : 0,
            ),
          ),
          duration: Motion.of(context, Motion.medium),
          curve: Motion.curve,
          builder: (_, shown, _) => AnimatedBuilder(
            animation: heading,
            builder: (_, _) {
              final facing = heading.value ?? 0;
              final turn = turnBetween(facing, bearing);
              return CustomPaint(
                painter: QiblaScenePainter(
                  heading: facing,
                  // Within reach of the mark, it is drawn towards it.
                  turn: turn * (1 - 0.7 * shown.dy),
                  hasDirection: hasDirection,
                  reveal: shown.dx,
                  confirmed: shown.dy,
                  hasGround: state != QiblaState.still,
                  horizon: horizon,
                  letter: north,
                  letterStyle: theme.textTheme.titleMedium!,
                  tones: SceneTones.of(theme),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
