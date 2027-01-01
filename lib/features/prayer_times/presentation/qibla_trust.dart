import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/presentation/satellite_row.dart';
import 'package:ascend/features/prayer_times/presentation/trust_row.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the page says about a reading. It changes far less often than the
/// heading, so the page is not built again for every sample.
typedef CompassQuality = ({
  Accuracy? accuracy,
  int? errorDegrees,
  bool hasMagnetNearby,
  bool isApproximate,
});

/// How far the direction can be trusted, for each of the two things it rests
/// on: where the phone points, and where it is.
class QiblaTrust extends StatelessWidget {
  const new({
    required this.compass,
    required this.hasNoCompass,
    required this.isWaiting,
    required this.place,
    super.key,
  });

  /// Null until the sensor speaks.
  final CompassQuality? compass;
  final bool hasNoCompass;
  final bool isWaiting;
  final Place place;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Its room is kept while waiting, so nothing jumps.
        AnimatedOpacity(
          opacity: isWaiting ? 0 : 1,
          duration: Motion.of(context, Motion.medium),
          curve: Motion.curve,
          child: _CompassRow(compass: compass, hasNoCompass: hasNoCompass),
        ),
        Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
        SatelliteRow(place: place),
      ],
    ),
  );
}

class _CompassRow extends ConsumerWidget {
  const new({required this.compass, required this.hasNoCompass});
  final CompassQuality? compass;
  final bool hasNoCompass;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    if (hasNoCompass) {
      return TrustRow(
        leading: const Icon(Icons.explore_off_outlined),
        title: l10n.compassName,
        text: l10n.noCompass,
      );
    }
    final accuracy = compass == null ? Accuracy.high : compass!.accuracy;
    final isLow = accuracy == Accuracy.low;
    return Semantics(
      liveRegion: true,
      child: TrustRow(
        isWarning: isLow,
        leading: SignalBars(
          accuracy: accuracy,
          color: isLow ? colors.onErrorContainer : colors.primary,
          empty: isLow ? colors.onErrorContainer : colors.onSurface,
        ),
        title: '${l10n.compassName} \u00B7 ${l10n.accuracyGrade(accuracy)}',
        text: switch (compass) {
          _ when isLow => [
            if (compass case CompassQuality(
              isApproximate: true,
              :final errorDegrees?,
            ))
              ref.formatter(context).digits(l10n.compassOffBy('$errorDegrees')),
            if (compass!.hasMagnetNearby)
              l10n.magnetNearby
            else
              l10n.calibrateHint,
          ].join(' '),
          CompassQuality(:final errorDegrees?) =>
            ref.formatter(context).digits(l10n.accuracyWithin('$errorDegrees')),
          _ => l10n.compassHint,
        },
      ),
    );
  }
}
