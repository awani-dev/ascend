import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/presentation/athkar_providers.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The day that is being filled. It begins at Fajr, as for the athkar, so that
/// what is done after midnight still belongs to the evening.
final Provider<CivilDate> zadDayProvider = athkarDayProvider;

final zadDaysProvider = AsyncNotifierProvider<ZadDaysController, ZadDays>(
  ZadDaysController.new,
);

/// What was done on which day.
class ZadDaysController extends AsyncNotifier<ZadDays> {
  @override
  Future<ZadDays> build() => ref.watch(servicesProvider).zad.days();

  /// Ticks [step] off for today.
  Future<void> finish(ZadStep step) async {
    _countForSupport();
    await ref.read(servicesProvider).zad.finish(step, ref.read(zadDayProvider));
    ref.invalidateSelf();
    if (step == ZadStep.review) ref.planZadReminder();
    await future;
  }

  /// Nothing is expected from today on, up to and with [last]. Without it,
  /// until [resume].
  Future<void> pause({CivilDate? last}) async {
    final first = ref.read(zadDayProvider);
    await ref
        .read(servicesProvider)
        .zad
        .pause(ZadPause(first: first, last: last));
    ref
      ..invalidateSelf()
      ..planZadReminder();
    await future;
  }

  /// Ends the pause, so that today counts again.
  Future<void> resume() async {
    await ref.read(servicesProvider).zad.resume(ref.read(zadDayProvider));
    ref
      ..invalidateSelf()
      ..planZadReminder();
    await future;
  }

  /// A round of dhikr or a set of athkar was finished. It counts once the user
  /// has made it a step.
  Future<void> finishDhikr() async {
    _countForSupport();
    if (ref.read(settingsProvider).zad.withDhikr) await finish(ZadStep.dhikr);
  }

  void _countForSupport() {
    final support = ref.read(settingsProvider).support;
    final counted = support.finishedOn(ref.read(zadDayProvider));
    if (identical(counted, support)) return;
    unawaited(
      ref
          .read(settingsProvider.notifier)
          .change((s) => s.copyWith(support: counted)),
    );
  }
}

extension ZadReminderPlan on Ref {
  /// What the reminder says has changed. Without one there is nothing to plan.
  /// [soon] is false while more changes follow.
  void planZadReminder({bool soon = true}) {
    if (read(settingsProvider).zad.reminder == null) return;
    final plan = read(replanProvider.notifier);
    soon ? plan.request() : plan.requestLater();
  }
}

/// The pause that today is in, if there is one.
final pauseProvider = Provider.autoDispose<ZadPause?>((ref) {
  final day = ref.watch(zadDayProvider);
  return ref.watch(zadDaysProvider).value?.pauseOn(day);
});

/// Days in a row up to today. 0 while they are not read yet.
final daysInARowProvider = Provider.autoDispose<int>(
  (ref) =>
      ref.watch(zadDaysProvider).value?.streak(ref.watch(zadDayProvider)) ?? 0,
);
