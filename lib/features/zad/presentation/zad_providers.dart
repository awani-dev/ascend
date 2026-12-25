import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/presentation/athkar_day.dart';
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
    await ref.read(servicesProvider).zad.finish(step, ref.read(zadDayProvider));
    ref.invalidateSelf();
    await future;
  }

  /// A round of dhikr or a set of athkar was finished. It counts once the user
  /// has made it a step.
  Future<void> finishDhikr() async {
    if (ref.read(settingsProvider).zad.withDhikr) await finish(ZadStep.dhikr);
  }
}

/// Days in a row up to today. 0 while they are not read yet.
final daysInARowProvider = Provider.autoDispose<int>(
  (ref) =>
      ref.watch(zadDaysProvider).value?.streak(ref.watch(zadDayProvider)) ?? 0,
);
