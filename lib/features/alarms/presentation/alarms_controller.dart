import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_line.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final alarmsProvider =
    AsyncNotifierProvider<AlarmsController, List<PrayerAlarm>>(
      AlarmsController.new,
    );

/// Works out rings by the same rules as the plan that is given to the system.
final alarmTriggerProvider = Provider.autoDispose<ComputeAlarmTrigger>((ref) {
  final hijriOf = ref.watch(hijriLookupProvider);
  return ComputeAlarmTrigger(
    hijriOf,
    isFasted: FastingDays(
      plan: ref.watch(settingsProvider.select((s) => s.fasting.plan)),
      hijriOf: hijriOf,
      answer: ref.watch(fastingProvider).value,
    ).isFasted,
  );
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
    return ref
        .read(alarmTriggerProvider)
        .next(
          alarm: alarm,
          schedule: schedule,
          now: ref.read(servicesProvider).clock.nowUtc(),
        );
  }

  /// Whether [alarm] cannot ring yet, but will once the user fasts.
  bool waitsForFast(PrayerAlarm alarm) =>
      alarm.occasion == AlarmOccasion.fasting &&
      ref.read(scheduleProvider) != null &&
      nextTrigger(alarm) == null &&
      nextTrigger(alarm.copyWith(occasion: AlarmOccasion.always)) != null;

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
