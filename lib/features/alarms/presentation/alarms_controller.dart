import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final alarmsProvider =
    AsyncNotifierProvider<AlarmsController, List<PrayerAlarm>>(
      AlarmsController.new,
    );

/// Saved alarms that cannot be read, and so do not ring.
final damagedAlarmsProvider = FutureProvider.autoDispose<List<AlarmId>>((ref) {
  ref.watch(alarmsProvider);
  return ref.watch(servicesProvider).alarms.damaged();
});

final class AlarmsController extends AsyncNotifier<List<PrayerAlarm>> {
  @override
  Future<List<PrayerAlarm>> build() {
    // A re-plan can switch off a one-time alarm that has rung.
    ref.watch(replanProvider);
    return ref.watch(servicesProvider).alarms.all();
  }

  Future<void> save(PrayerAlarm alarm) async {
    await ref.read(servicesProvider).alarms.save(_armed(alarm));
    await _reload();
  }

  Future<void> delete(AlarmId id) async {
    await ref.read(servicesProvider).alarms.delete(id);
    await _reload();
  }

  Future<void> deleteDamaged() async {
    final alarms = ref.read(servicesProvider).alarms;
    for (final id in await alarms.damaged()) {
      await alarms.delete(id);
    }
    await _reload();
  }

  Future<void> _reload() async {
    state = AsyncData(await ref.read(servicesProvider).alarms.all());
    ref.read(replanProvider.notifier).request();
  }

  /// A one-time alarm remembers its moment, so it can turn off afterwards.
  PrayerAlarm _armed(PrayerAlarm alarm) => alarm.copyWith(
    armedFor: () =>
        alarm.enabled && alarm.isOneTime ? nextTrigger(alarm) : null,
  );

  DateTime? nextTrigger(PrayerAlarm alarm) {
    final schedule = ref.read(scheduleProvider);
    if (schedule == null) return null;
    final settings = ref.read(settingsProvider);
    final hijri = ref.read(servicesProvider).hijriFor(settings);
    return ComputeAlarmTrigger(
      (date) => hijri
          .forDaytimeOf(date, adjustment: settings.hijri.dayAdjustment)
          .valueOrNull,
    ).next(
      alarm: alarm,
      schedule: schedule,
      now: ref.read(servicesProvider).clock.nowUtc(),
    );
  }

  PrayerAlarm draft() {
    final defaults = ref.read(settingsProvider).alarmDefaults;
    final now = ref.read(servicesProvider).clock.nowUtc();
    return PrayerAlarm(
      id: AlarmId(now.microsecondsSinceEpoch.toRadixString(36)),
      soundId: defaults.soundId,
      snooze: defaults.snooze,
      challenge: defaults.challenge,
    );
  }
}
