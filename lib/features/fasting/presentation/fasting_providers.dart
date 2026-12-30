import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fastingProvider =
    AsyncNotifierProvider<FastingController, FastingAnswer?>(
      FastingController.new,
    );

final class FastingController extends AsyncNotifier<FastingAnswer?> {
  @override
  Future<FastingAnswer?> build() =>
      ref.watch(servicesProvider).fasting.latest();

  Future<void> answer({required bool fasting}) async {
    final answer = (day: ref.read(todayProvider), fasting: fasting);
    state = AsyncData(answer);
    await ref.read(servicesProvider).fasting.save(answer);
    // Iftar reminders depend on the answer.
    ref.read(replanProvider.notifier).request();
  }
}

extension EditFastingPlan on SettingsController {
  void changePlan(FastingPlan Function(FastingPlan plan) edit) => unawaited(
    change(
      (s) =>
          s.copyWith(fasting: s.fasting.copyWith(plan: edit(s.fasting.plan))),
    ),
  );
}

/// Today's times, or null where they cannot be calculated.
final todayTimesProvider = Provider.autoDispose<PrayerDay?>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(prayerScheduleProvider)?.day(today).valueOrNull;
});

/// Whether the plan of the user has a fast on a day.
final plannedFastProvider = Provider.autoDispose.family<bool, CivilDate>(
  (ref, date) => ref
      .watch(settingsProvider.select((s) => s.fasting.plan))
      .includes(date, ref.watch(hijriOfDayProvider(date))),
);

/// Whether a day counts as fasted: the plan, and for today the answer.
final fastedDayProvider = Provider.autoDispose.family<bool, CivilDate>(
  (ref, date) => FastingDays(
    plan: ref.watch(settingsProvider.select((s) => s.fasting.plan)),
    hijriOf: (date) => ref.watch(hijriOfDayProvider(date)),
    answer: ref.watch(fastingProvider).value,
  ).isFasted(date),
);

/// The first fast of the plan from today on.
final nextFastProvider = Provider.autoDispose<CivilDate?>(
  (ref) => ref
      .watch(settingsProvider.select((s) => s.fasting.plan))
      .next(ref.watch(todayProvider), ref.watch(hijriLookupProvider)),
);

/// Finds the Hijri date of any day, for looking through many of them.
final hijriLookupProvider = Provider.autoDispose<HijriLookup>((ref) {
  final hijri = ref.watch(settingsProvider.select((s) => s.hijri));
  return ref
      .watch(servicesProvider)
      .hijriFor(ref.read(settingsProvider))
      .lookup(hijri.dayAdjustment);
});

final fastingStatusProvider = Provider.autoDispose<FastingStatus>((ref) {
  final day = ref.watch(todayTimesProvider);
  final answer = ref.watch(fastingProvider);
  // Nothing is shown until the stored answer is known, so it never flickers.
  if (day == null || answer.isLoading) return FastingStatus.hidden;
  final today = ref.watch(todayProvider);
  final status = FastingStatus.resolve(
    answer: answer.value,
    isPlanned: ref.watch(plannedFastProvider(today)),
    isForbidden: FastingPlan.isForbidden(ref.watch(hijriOfDayProvider(today))),
    today: today,
    now: ref.watch(nowProvider),
    fajr: day[Prayer.fajr],
    maghrib: day[Prayer.maghrib],
  );
  final asks = ref.watch(settingsProvider.select((s) => s.fasting.askOnHome));
  return switch (status) {
    FastingStatus.unanswered ||
    FastingStatus.dayOver when !asks => FastingStatus.hidden,
    _ => status,
  };
});
