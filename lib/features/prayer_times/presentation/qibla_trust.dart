import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/presentation/satellite_row.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What the page says about a reading. It changes far less often than the
/// heading, so the page is not built again for every sample.
typedef CompassQuality = ({
  Accuracy? accuracy,
  int? errorDegrees,
  bool hasMagnetNearby,
});

extension AccuracyWords on AppLocalizations {
  String accuracyGrade(Accuracy? accuracy) => switch (accuracy) {
    null => accuracyUnknown,
    Accuracy.low => accuracyLow,
    Accuracy.medium => accuracyMedium,
    Accuracy.high => accuracyHigh,
  };
}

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
        // Home names the city beside its compass, so it is changed from here.
        TrustRow(
          leading: const Icon(Icons.place_outlined),
          title: context.l10n.location,
          text: place.nameFor(context.languageCode),
          onTap: () => unawaited(context.push('/location')),
        ),
        const _Line(),
        // Its room is kept while waiting, so nothing jumps.
        AnimatedOpacity(
          opacity: isWaiting ? 0 : 1,
          duration: Motion.of(context, Motion.medium),
          curve: Motion.curve,
          child: _CompassRow(compass: compass, hasNoCompass: hasNoCompass),
        ),
        const _Line(),
        SatelliteRow(place: place),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      Divider(height: 1, color: Theme.of(context).colorScheme.outlineVariant);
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
          CompassQuality(hasMagnetNearby: true) => l10n.magnetNearby,
          _ when isLow => l10n.calibrateHint,
          CompassQuality(:final errorDegrees?) =>
            ref.formatter(context).digits(l10n.accuracyWithin('$errorDegrees')),
          _ => l10n.compassHint,
        },
      ),
    );
  }
}

/// A sign, a name and what it means. The page measures its height before it is
/// laid out, and a [ListTile] gives too little when large text wraps.
class TrustRow extends StatelessWidget {
  const new({
    required this.leading,
    required this.title,
    required this.text,
    this.isWarning = false,
    this.onTap,
    super.key,
  });

  final Widget leading;
  final String title;
  final String text;
  final bool isWarning;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isWarning ? colors.onErrorContainer : null;
    return MergeSemantics(
      child: Material(
        color: isWarning ? colors.errorContainer : Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              spacing: 16,
              children: [
                IconTheme.merge(
                  data: IconThemeData(color: color ?? colors.onSurfaceVariant),
                  child: SizedBox(width: 24, child: leading),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: color,
                        ),
                      ),
                      Text(
                        text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: color ?? colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(
                    Icons.chevron_right_outlined,
                    color: colors.onSurfaceVariant,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Three bars, as for the strength of a signal.
class SignalBars extends StatelessWidget {
  const new({
    required this.accuracy,
    required this.color,
    required this.empty,
    super.key,
  });

  final Accuracy? accuracy;
  final Color color;
  final Color empty;

  @override
  Widget build(BuildContext context) {
    final count = switch (accuracy) {
      null => 0,
      Accuracy.low => 1,
      Accuracy.medium => 2,
      Accuracy.high => 3,
    };
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          for (var i = 1; i <= 3; i++)
            Container(
              width: 4,
              height: 4.0 + 5 * i,
              decoration: BoxDecoration(
                borderRadius: Corners.bar,
                color: i <= count ? color : empty.withValues(alpha: 0.25),
              ),
            ),
        ],
      ),
    );
  }
}
