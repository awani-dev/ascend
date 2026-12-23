import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading_progress.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final readingProvider =
    AsyncNotifierProvider<ReadingController, ReadingProgress>(
      ReadingController.new,
    );

/// Keeps the daily goal, the streak and the verses already read.
class ReadingController extends AsyncNotifier<ReadingProgress> {
  @override
  Future<ReadingProgress> build() =>
      ref.watch(servicesProvider).quran.progress(ref.watch(todayProvider));

  /// Records [refs] as read now and returns what that achieved.
  Future<List<ReadingEvent>> markRead(Iterable<AyahRef> refs) async {
    final quran = ref.read(servicesProvider).quran;
    final day = ref.read(todayProvider);
    final goal = ref.read(settingsProvider).quran.dailyGoal;
    final surahs = await ref.read(surahsProvider.future);
    final before = await future;
    final (now, events) = before.after(
      refs,
      day: day,
      goal: goal,
      surahs: surahs,
    );
    state = AsyncData(now);
    await quran.saveRead(
      refs,
      day: day,
      round: before.round,
      reachedGoal: now.goalDays.length > before.goalDays.length,
      nextRound: now.round,
    );
    return events;
  }
}
