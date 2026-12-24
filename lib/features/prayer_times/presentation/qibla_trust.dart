import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What the page says about a reading. It changes far less often than the
/// heading, so the page is not built again for every sample.
typedef CompassQuality = ({
  CompassAccuracy? accuracy,
  int? errorDegrees,
  bool hasMagnetNearby,
});

/// How far the direction can be trusted, for each of the two things it rests
/// on: where the phone points, and where it is.
class QiblaTrust extends ConsumerWidget {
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

  /// A city is a point in its middle. The user is somewhere around it.
  static const _cityRadius = 15000.0;

  /// The smallest turn worth a word. A compass is less exact than this.
  static const _smallest = 1;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Its room is kept while waiting, so nothing jumps.
          AnimatedOpacity(
            opacity: isWaiting ? 0 : 1,
            duration: Motion.of(context, Motion.medium),
            curve: Motion.curve,
            child: _compassTile(context, ref),
          ),
          Divider(height: 1, color: colors.outlineVariant),
          _locationTile(context, ref),
        ],
      ),
    );
  }

  Widget _compassTile(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    if (hasNoCompass) {
      return ListTile(
        leading: const Icon(Icons.explore_off_outlined),
        title: Text(l10n.compassName),
        subtitle: Text(l10n.noCompass),
      );
    }
    final accuracy = compass == null ? CompassAccuracy.high : compass!.accuracy;
    final isLow = accuracy == CompassAccuracy.low;
    final color = isLow ? colors.onErrorContainer : null;
    final grade = switch (accuracy) {
      null => l10n.accuracyUnknown,
      CompassAccuracy.low => l10n.accuracyLow,
      CompassAccuracy.medium => l10n.accuracyMedium,
      CompassAccuracy.high => l10n.accuracyHigh,
    };
    return Semantics(
      liveRegion: true,
      child: ListTile(
        tileColor: isLow ? colors.errorContainer : null,
        textColor: color,
        leading: _Bars(
          count: switch (accuracy) {
            null => 0,
            CompassAccuracy.low => 1,
            CompassAccuracy.medium => 2,
            CompassAccuracy.high => 3,
          },
          color: isLow ? colors.onErrorContainer : colors.primary,
          empty: color ?? colors.onSurface,
        ),
        title: Text('${l10n.compassName} \u00B7 $grade'),
        subtitle: Text(switch (compass) {
          CompassQuality(hasMagnetNearby: true) => l10n.magnetNearby,
          _ when isLow => l10n.calibrateHint,
          CompassQuality(:final errorDegrees?) =>
            ref.formatter(context).digits(l10n.accuracyWithin('$errorDegrees')),
          _ => l10n.compassHint,
        }),
      ),
    );
  }

  Widget _locationTile(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final accuracy = place.accuracyMeters;
    final (icon, title) = switch (place.source) {
      LocationSource.gps => (
        Icons.my_location_outlined,
        accuracy == null
            ? l10n.locationFromGps
            : l10n.locationWithin(format.distance(accuracy)),
      ),
      LocationSource.city => (
        Icons.location_city_outlined,
        l10n.locationCityCenter,
      ),
      LocationSource.manual => (
        Icons.edit_location_alt_outlined,
        l10n.locationByHand,
      ),
    };
    final radius = place.source == LocationSource.city ? _cityRadius : accuracy;
    final error = radius == null ? null : qiblaError(place.point, radius);
    final effect = switch (error) {
      null when place.source == LocationSource.manual => null,
      null => l10n.locationUpdateHint,
      < _smallest => l10n.qiblaUnaffected,
      < 45 => format.digits(l10n.qiblaAffected('${error.ceil()}')),
      _ => l10n.qiblaTooClose,
    };
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: effect == null ? null : Text(effect),
      trailing: const Icon(Icons.chevron_right_outlined),
      // A more exact place is found or chosen there.
      onTap: () => unawaited(context.push('/location')),
    );
  }
}

/// Three bars, as for the strength of a signal.
class _Bars extends StatelessWidget {
  const new({required this.count, required this.color, required this.empty});

  final int count;
  final Color color;
  final Color empty;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 24,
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
                borderRadius: BorderRadius.circular(2),
                color: i <= count ? color : empty.withValues(alpha: 0.25),
              ),
            ),
        ],
      ),
    ),
  );
}
