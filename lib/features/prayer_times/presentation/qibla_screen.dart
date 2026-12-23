import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_compass.dart';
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

/// What the page says about a reading. It changes far less often than the
/// heading, so the page is not built again for every sample.
typedef _Quality = ({
  CompassAccuracy? accuracy,
  int? errorDegrees,
  bool hasMagnetNearby,
});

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
    final format = ref.formatter(context);
    final place = ref.watch(settingsProvider.select((s) => s.place));
    final theme = Theme.of(context);
    if (place == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.qibla)),
        body: Center(child: Text(l10n.locationNeeded)),
      );
    }
    final bearing = qiblaBearing(place.point);
    ref.listen(compassProvider, (_, now) => _onReading(now, bearing));
    final quality = ref.watch(
      compassProvider.select<_Quality?>(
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
    return Scaffold(
      appBar: AppBar(title: Text(l10n.qibla)),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            children: [
              // There from the first frame. The direction on it, the words
              // and the accuracy appear in one go, once all are known.
              QiblaCompass(
                heading: _heading,
                bearing: bearing,
                state: state,
                errorDegrees:
                    quality?.errorDegrees?.toDouble() ??
                    switch (quality?.accuracy) {
                      CompassAccuracy.medium => 20,
                      _ => 10,
                    },
                north: l10n.northShort,
              ),
              const SizedBox(height: 16),
              AnimatedOpacity(
                opacity: state == QiblaState.waiting ? 0 : 1,
                duration: Motion.of(context, Motion.medium),
                curve: Motion.curve,
                child: Column(
                  children: [
                    // As tall as the tallest, so nothing below ever jumps.
                    IndexedStack(
                      alignment: Alignment.center,
                      index: state.index,
                      children: [
                        const SizedBox.shrink(),
                        _Headline(
                          format.digits(l10n.degreesFromNorth(bearing.round())),
                        ),
                        _Headline(l10n.compassUnreliable),
                        _TurnReadout(heading: _heading, bearing: bearing),
                        _Headline(l10n.facingQibla),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Invisible while waiting, but its room is kept.
                    if (!hasNoCompass)
                      _Accuracy(
                        quality ??
                            const (
                              accuracy: CompassAccuracy.high,
                              errorDegrees: null,
                              hasMagnetNearby: false,
                            ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      switch (quality) {
                        null when hasNoCompass => l10n.noCompass,
                        null => l10n.turnPhone,
                        _ when quality.hasMagnetNearby => l10n.magnetNearby,
                        _ when quality.accuracy == CompassAccuracy.low =>
                          l10n.calibrateHint,
                        _ when _aligned =>
                          quality.accuracy == CompassAccuracy.high
                              ? l10n.compassHint
                              : l10n.calibrateHint,
                        _ => l10n.turnPhone,
                      },
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const new(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.titleFont(Theme.of(context).textTheme.headlineMedium),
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

/// How far the compass can be trusted, on one line under it.
class _Accuracy extends ConsumerWidget {
  const new(this.reading);
  final _Quality reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isLow = reading.accuracy == CompassAccuracy.low;
    final color = isLow ? colors.onErrorContainer : colors.onSurface;
    final bars = switch (reading.accuracy) {
      null => 0,
      CompassAccuracy.low => 1,
      CompassAccuracy.medium => 2,
      CompassAccuracy.high => 3,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isLow ? colors.errorContainer : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 1; i <= 3; i++)
                    Container(
                      width: 4,
                      height: 4.0 + 4 * i,
                      margin: const EdgeInsetsDirectional.only(end: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: i <= bars
                            ? (isLow ? color : colors.primary)
                            : color.withValues(alpha: 0.25),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  [
                    switch (reading.accuracy) {
                      null => l10n.accuracyUnknown,
                      CompassAccuracy.low => l10n.accuracyLow,
                      CompassAccuracy.medium => l10n.accuracyMedium,
                      CompassAccuracy.high => l10n.accuracyHigh,
                    },
                    if (reading.errorDegrees case final error?)
                      ref
                          .formatter(context)
                          .digits(l10n.accuracyWithin('$error')),
                  ].join(' \u00B7 '),
                  style: theme.textTheme.labelLarge?.copyWith(color: color),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
