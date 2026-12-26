import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/qibla.dart';
import 'package:ascend/features/prayer_times/domain/satellites.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_compass.dart';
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

final compassSamplesProvider = StreamProvider.autoDispose<CompassSample>(
  (ref) => ref
      .watch(servicesProvider)
      .device
      .headings(earth: () => ref.read(_earthFieldProvider).value),
);

/// Kept once known: it depends only on where the user is.
final _earthFieldProvider = FutureProvider<MagneticField?>((ref) async {
  final here = ref.watch(hereProvider);
  if (here == null) return null;
  return await ref.watch(servicesProvider).device.magneticField(here);
});

/// Null until the phone gives a direction.
final compassProvider = Provider.autoDispose<CompassReading?>((ref) {
  final earth = ref.watch(_earthFieldProvider);
  final sample = ref.watch(compassSamplesProvider).value;
  // Without the correction the arrow would jump a moment later. While it is
  // looked up for a new position, the one before serves.
  if (sample == null || (earth.isLoading && !earth.hasValue)) return null;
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
