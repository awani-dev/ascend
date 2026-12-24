import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_compass.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_globe.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_scene.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_trust.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final _samplesProvider = StreamProvider.autoDispose<CompassSample>(
  (ref) => ref.watch(servicesProvider).device.headings(),
);

/// Kept once known: it depends only on the place.
final _earthFieldProvider = FutureProvider<MagneticField?>((ref) async {
  final place = ref.watch(settingsProvider.select((s) => s.place));
  if (place == null) return null;
  return await ref.watch(servicesProvider).device.magneticField(place.point);
});

/// Null until the phone gives a direction.
final compassProvider = Provider.autoDispose<CompassReading?>((ref) {
  final earth = ref.watch(_earthFieldProvider);
  final sample = ref.watch(_samplesProvider).value;
  // Without the correction the arrow would jump a moment later.
  if (sample == null || earth.isLoading) return null;
  return CompassReading.from(sample, earth.value);
});

/// Wakes the sensor before the page is there: it takes a moment to give its
/// first direction. Without the page it sleeps again soon after.
void warmUpCompass(BuildContext context) {
  final warm = ProviderScope.containerOf(
    context,
    listen: false,
  ).listen(compassProvider, (_, _) {});
  Timer(const Duration(seconds: 2), warm.close);
}

class QiblaScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen>
    with SingleTickerProviderStateMixin {
  /// Close enough to count as facing the Qibla, and far enough to stop. The
  /// gap keeps a trembling hand from switching between the two.
  static const _enter = 4;
  static const _leave = 7;

  late final _heading = SmoothHeading(this);
  bool _aligned = false;

  /// Without a word from the sensor by then, there is no compass.
  late final Timer _patience;
  bool _gaveUp = false;

  /// A sensor that just woke may doubt itself for a moment. A low grade is
  /// believed only after that, so the calibration help does not flash by.
  late final Timer _waking;
  bool _isAwake = false;

  @override
  void initState() {
    super.initState();
    _patience = Timer(const Duration(milliseconds: 1500), () {
      if (_heading.value == null) setState(() => _gaveUp = true);
    });
    _waking = Timer(
      const Duration(milliseconds: 600),
      () => setState(() => _isAwake = true),
    );
    // Already known when the sensor was woken in time.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final place = ref.read(settingsProvider).place;
      if (!mounted || place == null) return;
      _onReading(ref.read(compassProvider), qiblaBearing(place.point));
    });
  }

  @override
  void dispose() {
    _patience.cancel();
    _waking.cancel();
    _heading.dispose();
    super.dispose();
  }

  void _onReading(CompassReading? reading, double bearing) {
    if (reading != null) _heading.moveTo(reading.heading);
    // An unreliable compass must not confirm a direction.
    final aligned =
        reading != null &&
        reading.isReliable &&
        reading.turnTo(bearing).abs() <= (_aligned ? _leave : _enter);
    if (aligned == _aligned) return;
    setState(() => _aligned = aligned);
    // Felt as well as seen, so the phone can lie flat out of sight.
    if (aligned) ref.read(hapticsProvider).play(HapticCue.milestone);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final place = ref.watch(settingsProvider.select((s) => s.place));
    if (place == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.qibla)),
        body: Center(child: Text(l10n.locationNeeded)),
      );
    }
    final bearing = qiblaBearing(place.point);
    ref.listen(compassProvider, (_, now) => _onReading(now, bearing));
    final quality = ref.watch(
      compassProvider.select<CompassQuality?>(
        (r) => r == null
            ? null
            : (
                accuracy: r.accuracy,
                errorDegrees: r.errorDegrees?.round(),
                hasMagnetNearby: r.hasMagnetNearby,
              ),
      ),
    );
    final hasNoCompass =
        quality == null &&
        (_gaveUp || ref.watch(_samplesProvider.select((s) => s.hasError)));
    final isLow = quality?.accuracy == CompassAccuracy.low;
    final state = hasNoCompass
        ? QiblaState.still
        : quality == null || _heading.value == null || (isLow && !_isAwake)
        ? QiblaState.waiting
        : isLow
        ? QiblaState.unreliable
        : _aligned
        ? QiblaState.facing
        : QiblaState.turning;
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;
    // The words over the view have a fixed room, so the horizon stays put.
    final readoutHeight = MediaQuery.textScalerOf(context)
        .scale(112)
        .clamp(112.0, 168.0);
    final isWaiting = state == QiblaState.waiting;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l10n.qibla),
        backgroundColor: Colors.transparent,
      ),
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Stack(
              children: [
                // There from the first frame. The direction in it, the words
                // and the accuracy appear in one go, once all are known.
                Positioned.fill(
                  child: QiblaScene(
                    heading: _heading,
                    bearing: bearing,
                    state: state,
                    horizon:
                        top +
                        readoutHeight +
                        (MediaQuery.heightOf(context) * 0.165).clamp(104, 136),
                    north: l10n.northShort,
                  ),
                ),
                Column(
                  children: [
                    SizedBox(height: top),
                    SizedBox(
                      height: readoutHeight,
                      width: double.infinity,
                      child: AnimatedOpacity(
                        opacity: isWaiting ? 0 : 1,
                        duration: Motion.of(context, Motion.medium),
                        curve: Motion.curve,
                        child: _Readout(
                          state: state,
                          heading: _heading,
                          bearing: bearing,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 280),
                        child: switch (state) {
                          QiblaState.still => Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 360,
                                ),
                                child: AspectRatio(
                                  aspectRatio: 1,
                                  child: QiblaGlobe(
                                    from: place.point,
                                    isLarge: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          QiblaState.unreliable => const Center(
                            child: FigureEight(size: 200),
                          ),
                          _ => Align(
                            alignment: AlignmentDirectional.bottomStart,
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: SizedBox.square(
                                dimension: 96,
                                child: QiblaGlobe(from: place.point),
                              ),
                            ),
                          ),
                        },
                      ),
                    ),
                    ReadableWidth(
                      child: SafeArea(
                        top: false,
                        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: QiblaTrust(
                          compass: quality,
                          hasNoCompass: hasNoCompass,
                          isWaiting: isWaiting,
                          place: place,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Which way to turn, or why that cannot be told.
class _Readout extends ConsumerWidget {
  const new({
    required this.state,
    required this.heading,
    required this.bearing,
  });

  final QiblaState state;
  final SmoothHeading heading;
  final double bearing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: switch (state) {
        QiblaState.waiting => null,
        QiblaState.still => _Headline(
          ref.formatter(context).digits(l10n.degreesFromNorth(bearing.round())),
        ),
        QiblaState.unreliable => _Headline(l10n.compassUnreliable),
        QiblaState.turning => FittedBox(
          fit: BoxFit.scaleDown,
          child: _TurnReadout(heading: heading, bearing: bearing),
        ),
        QiblaState.facing => _Headline(l10n.facingQibla),
      },
    );
  }
}

class _Headline extends StatelessWidget {
  const new(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Center(
      child: LayoutBuilder(
        builder: (context, constraints) => FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: context.titleFont(
                Theme.of(context).textTheme.headlineMedium,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// How far to turn, in large figures, and to which side.
class _TurnReadout extends ConsumerWidget {
  const new({required this.heading, required this.bearing});
  final SmoothHeading heading;
  final double bearing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    return AnimatedBuilder(
      animation: heading,
      builder: (_, _) {
        final turn = turnBetween(heading.value ?? 0, bearing);
        final side = turn < 0 ? l10n.toYourLeft : l10n.toYourRight;
        String degrees(int value) => format.digits('$value\u00B0');
        return Semantics(
          liveRegion: true,
          // Spoken in steps: every single degree would never let it finish.
          label: '${degrees((turn.abs() / 15).ceil() * 15)} $side',
          excludeSemantics: true,
          child: Column(
            children: [
              Text(
                degrees(turn.abs().round()),
                style: theme.textTheme.displayLarge?.copyWith(
                  height: 1.1,
                  fontWeight: FontWeight.w600,
                  fontFeatures: tabularFigures,
                ),
              ),
              Text(
                side,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
