import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:ascend/features/prayer_times/domain/satellites.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_compass.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_trust.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Listens while the page is in sight. The receiver needs a lot of power, so
/// it rests as soon as the app is left. Coming back, the permission may have
/// changed as well.
final satellitesProvider = StreamProvider.autoDispose<SatelliteReading>((ref) {
  final device = ref.watch(servicesProvider).device;
  final readings = StreamController<SatelliteReading>();
  StreamSubscription<SatelliteReading>? source;
  void rest() {
    unawaited(source?.cancel());
    source = null;
  }

  void listen() {
    rest();
    source = device.satellites().listen(
      readings.add,
      onError: readings.addError,
    );
  }

  final lifecycle = AppLifecycleListener(onHide: rest, onShow: listen);
  ref.onDispose(() {
    lifecycle.dispose();
    rest();
    unawaited(readings.close());
  });
  listen();
  return readings.stream;
});

/// Where the Qibla is measured from: the chosen place, until satellites know
/// better. The place itself, and with it the prayer times, stays as chosen.
final hereProvider = NotifierProvider<Here, GeoPoint?>(Here.new);

final class Here extends Notifier<GeoPoint?> {
  /// A rougher position than this is no better than the place.
  static const _roughest = 200.0;

  /// Smaller changes are only the tremble of the signal.
  static const _smallestTurn = 0.5;
  static const _smallestMove = 1000.0;

  @override
  GeoPoint? build() =>
      ref.watch(settingsProvider.select((s) => s.place))?.point;

  void follow(SatelliteReading reading) {
    final before = state;
    final fix = reading.fix;
    if (before == null || fix == null || !reading.isFound) return;
    if ((fix.accuracyMeters ?? _roughest) > _roughest) return;
    final turn = turnBetween(qiblaBearing(before), qiblaBearing(fix.point));
    if (turn.abs() < _smallestTurn &&
        before.metersTo(fix.point) < _smallestMove) {
      return;
    }
    state = fix.point;
  }
}

/// How well satellites know where the phone is, second by second.
class SatelliteRow extends ConsumerWidget {
  const new({required this.place, super.key});
  final Place place;

  /// A city is a point in its middle. The user is somewhere around it.
  static const _cityRadius = 15000.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final satellites = ref.watch(satellitesProvider);
    final reading =
        satellites.value ??
        SatelliteReading(
          access: satellites.hasError
              ? SatelliteAccess.unavailable
              : SatelliteAccess.on,
        );
    return switch (reading.access) {
      SatelliteAccess.on => _listening(context, ref, reading),
      SatelliteAccess.notAllowed => TrustRow(
        leading: const Icon(Icons.satellite_alt_outlined),
        title: l10n.satellites,
        text: _lines([l10n.satellitesNotAllowed, _without(context, ref)]),
        onTap: () => unawaited(_allow(context, ref)),
      ),
      SatelliteAccess.turnedOff => TrustRow(
        leading: const Icon(Icons.satellite_alt_outlined),
        title: l10n.satellites,
        text: _lines([l10n.satellitesOff, _without(context, ref)]),
        onTap: () =>
            unawaited(ref.read(servicesProvider).locator.openLocationSwitch()),
      ),
      SatelliteAccess.unavailable => TrustRow(
        leading: const Icon(Icons.satellite_alt_outlined),
        title: l10n.satellites,
        text: _lines([l10n.satellitesUnavailable, _without(context, ref)]),
      ),
    };
  }

  Widget _listening(
    BuildContext context,
    WidgetRef ref,
    SatelliteReading reading,
  ) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final inView = reading.inView ?? 0;
    final fix = reading.fix;
    final accuracy = reading.accuracy;
    final grade = accuracy == null
        ? l10n.satellitesSearching
        : l10n.accuracyGrade(accuracy);
    final colors = Theme.of(context).colorScheme;
    return TrustRow(
      leading: SignalBars(
        accuracy: accuracy,
        color: colors.primary,
        empty: colors.onSurface,
      ),
      title: '${l10n.satellites} \u00B7 $grade',
      text: switch (fix) {
        (:final point, accuracyMeters: final meters?) when reading.isFound =>
          _lines([
            format.digits(switch ((reading.used, reading.inView)) {
              (final used?, final inView?) => l10n.satellitesFound(
                format.distance(meters),
                '$used',
                '$inView',
              ),
              _ => l10n.satellitesWithin(format.distance(meters)),
            }),
            if (qiblaError(point, meters) >= 45) l10n.qiblaTooClose,
          ]),
        null => _lines([
          format.digits(l10n.satellitesInView('$inView')),
          _without(context, ref),
        ]),
        _ => _lines([
          format.digits(l10n.satellitesInView('$inView')),
          format.digits(
            l10n.satellitesLastPosition(
              reading.age.inMinutes < 1
                  ? l10n.seconds(reading.age.inSeconds)
                  : l10n.minutesShort(reading.age.inMinutes),
            ),
          ),
        ]),
      },
    );
  }

  static String _lines(List<String?> lines) => lines.nonNulls.join('\n');

  /// What the chosen place alone may do to the Qibla. It matters only close to
  /// Makkah, so elsewhere there is nothing to say.
  String? _without(BuildContext context, WidgetRef ref) {
    final radius = place.source == LocationSource.city
        ? _cityRadius
        : place.accuracyMeters;
    if (radius == null) return null;
    final l10n = context.l10n;
    return switch (qiblaError(place.point, radius)) {
      < 1 => null,
      < 45 && final error =>
        ref
            .formatter(context)
            .digits(l10n.satellitesWithout('${error.ceil()}')),
      _ => l10n.qiblaTooClose,
    };
  }

  Future<void> _allow(BuildContext context, WidgetRef ref) async {
    final services = ref.read(servicesProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final isAllowed = await services.locator.askForExact();
    if (!context.mounted) return;
    if (isAllowed) return ref.invalidate(satellitesProvider);
    // The phone may not ask again, and then only its settings help.
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.satellitesNotAllowed),
          action: SnackBarAction(
            label: l10n.openSettings,
            onPressed: () => unawaited(
              services.device.openSettings(SystemSettingsTarget.app),
            ),
          ),
        ),
      );
  }
}
