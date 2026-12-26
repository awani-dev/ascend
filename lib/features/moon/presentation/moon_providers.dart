import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/moon/domain/moon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A day's moon: its name for the whole day, and its light that evening.
typedef MoonOfDay = ({MoonPhase phase, MoonLight light});

final moonZoneProvider = Provider.autoDispose<String>(
  (ref) => ref.watch(settingsProvider.select((s) => s.place?.zoneId)) ?? 'UTC',
);

final moonOfDayProvider = Provider.autoDispose.family<MoonOfDay, CivilDate>((
  ref,
  date,
) {
  final zones = ref.watch(servicesProvider).zones;
  final zone = ref.watch(moonZoneProvider);
  DateTime at(CivilDate day, int hour) =>
      zones.instantAt(day, MinuteOfDay(hour * 60), zone);
  return (
    phase: Moon.phaseBetween(at(date, 0), at(date.addDays(1), 0)),
    light: Moon.lightAt(at(date, 20)),
  );
});

/// Whether the moon is seen from south of the equator, where it is mirrored.
final isSouthernProvider = Provider.autoDispose<bool>(
  (ref) =>
      ref.watch(settingsProvider.select((s) => s.place?.point.latitude ?? 0)) <
      0,
);
