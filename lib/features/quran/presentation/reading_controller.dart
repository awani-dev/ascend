import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/quran_repository.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/domain/reading_progress.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final ayahOrderProvider = FutureProvider<AyahOrder>(
  (ref) async => AyahOrder(await ref.watch(surahsProvider.future)),
);

final readingsProvider = AsyncNotifierProvider<ReadingsController, Readings>(
  ReadingsController.new,
);

/// The readings the user keeps, and which one goes on.
class ReadingsController extends AsyncNotifier<Readings> {
  QuranRepository get _quran => ref.read(servicesProvider).quran;

  @override
  Future<Readings> build() => ref.watch(servicesProvider).quran.readings();

  /// Starts a new reading, which is then the one that goes on.
  Future<void> add(String name, AyahRef start) async {
    final ids = (await future).all.map((r) => r.id);
    final id = ids.reduce((a, b) => a > b ? a : b) + 1;
    await save(Reading(id: id, name: name, start: start));
    await choose(id);
  }

  Future<void> save(Reading reading) async {
    await _quran.saveReading(reading);
    await _reload();
  }

  Future<void> choose(int id) async {
    await _quran.chooseReading(id);
    await _reload();
  }

  Future<void> delete(int id) async {
    await _quran.deleteReading(id);
    await _reload();
  }

  Future<void> _reload() async => state = AsyncData(await _quran.readings());

  /// The current reading after reading on. It is stored with its verses.
  void _replaceCurrent(Reading reading) {
    final all = state.requireValue.all;
    state = AsyncData(
      Readings([
        for (final r in all)
          if (r.id == reading.id) reading else r,
      ], currentId: reading.id),
    );
  }
}

/// How many verses were read in each reading, by its id.
final readCountsProvider = FutureProvider.autoDispose<Map<int, int>>((ref) {
  ref.watch(readingsProvider);
  return ref.watch(servicesProvider).quran.readCounts();
});

final readingProgressProvider =
    AsyncNotifierProvider<ReadingProgressController, ReadingProgress>(
      ReadingProgressController.new,
    );

/// All verses ever read with Continue reading.
final versesReadProvider = FutureProvider.autoDispose<int>((ref) {
  ref.watch(readingProgressProvider);
  return ref.watch(servicesProvider).quran.versesRead();
});

/// Keeps the place in the current reading, the verses already read in it, and
/// the daily goal.
class ReadingProgressController extends AsyncNotifier<ReadingProgress> {
  @override
  Future<ReadingProgress> build() async {
    final day = ref.watch(zadDayProvider);
    await ref.watch(readingsProvider.selectAsync((r) => r.current.id));
    final readings = await ref.read(readingsProvider.future);
    return await ref
        .watch(servicesProvider)
        .quran
        .progress(day, readings.current);
  }

  /// Records that the verses from [first] to [last] were read, and returns
  /// what that achieved. Null when they do not go on from the current place,
  /// because then nothing counts.
  Future<List<ReadingEvent>?> recordRead(AyahRef first, AyahRef last) async {
    final quran = ref.read(servicesProvider).quran;
    final order = await ref.read(ayahOrderProvider.future);
    await ref.read(readingsProvider.future);
    await future;
    // From here on nothing can come between reading and writing the state.
    final reading = ref.read(readingsProvider).requireValue.current;
    final before = state.requireValue;
    final refs = order.newAyahsIn(reading, first, last);
    if (refs.isEmpty) return null;
    final day = ref.read(zadDayProvider);
    final (now, events) = before.after(
      refs,
      day: day,
      goal: ref.read(settingsProvider).quran.dailyGoal,
      surahs: order.surahs,
    );
    final after = reading.copyWith(last: refs.last, round: now.round);
    state = AsyncData(now);
    ref.read(readingsProvider.notifier)._replaceCurrent(after);
    final reachedGoal = now.goalDays.length > before.goalDays.length;
    // Both begin at once, so that nothing can come between a goal and its day.
    await Future.wait([
      quran.saveRead(
        after,
        refs,
        day: day,
        round: before.round,
        reachedGoal: reachedGoal,
      ),
      if (reachedGoal) ref.read(zadDaysProvider.notifier).finish(ZadStep.read),
    ]);
    // The goal is part of Zad, and quiet with it.
    final isShown = ref.read(settingsProvider).zad.isShown;
    return [
      for (final event in events)
        if (isShown || event is! GoalReached) event,
    ];
  }
}
