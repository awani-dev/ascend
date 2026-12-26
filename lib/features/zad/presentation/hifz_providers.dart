import 'dart:async';

import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/zad/domain/covered_words.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/review_plan.dart';
import 'package:ascend/features/zad/domain/today_steps.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/domain/zad_repository.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final hifzProvider = AsyncNotifierProvider<HifzController, Hifz>(
  HifzController.new,
);

/// Everything the user memorizes.
class HifzController extends AsyncNotifier<Hifz> {
  ZadRepository get _zad => ref.read(servicesProvider).zad;

  @override
  Future<Hifz> build() => ref.watch(servicesProvider).zad.hifz();

  Future<void> save(Iterable<HifzAyah> ayahs) async {
    await _zad.save(ayahs);
    state = AsyncData(await _zad.hifz());
    ref.planZadReminder();
  }

  Future<void> remove(Iterable<AyahRef> refs) async {
    await _zad.remove(refs);
    state = AsyncData(await _zad.hifz());
    ref.planZadReminder();
  }

  /// Stores how [at] went, before anything else can happen to it. [slipped]
  /// are the words that needed help.
  Future<void> answer(
    AyahRef at,
    Recall recall, {
    required int seconds,
    Iterable<int> slipped = const [],
  }) async {
    final hifz = await future;
    final ayah = hifz.byRef[at];
    if (ayah == null) return;
    final day = ref.read(zadDayProvider);
    final ladder = ref.read(settingsProvider).zad.ladder;
    final after = ayah.remembered(
      ladder.after(ayah.memory, recall, day),
      slipped: slipped,
    );
    await _zad.saveAnswer(
      after,
      HifzAnswer(day: day, ref: at, recall: recall, seconds: seconds),
    );
    state = AsyncData(Hifz({...hifz.byRef, at: after}.values));
    ref.planZadReminder(soon: false);
  }

  /// Everything for today was reviewed and learned.
  Future<void> finishDay() =>
      ref.read(zadDaysProvider.notifier).finish(ZadStep.review);
}

/// Read once, and only when something is memorized.
final letterCountsProvider = FutureProvider<Map<AyahRef, int>>(
  (ref) => ref.watch(servicesProvider).quran.letterCounts(),
);

/// What is left today, and what will be there tomorrow.
typedef HifzDay = ({
  CivilDate day,
  ReviewPlan today,
  ReviewPlan tomorrow,

  /// How many answers there were today.
  int answered,

  /// How many verses there are to review and to learn today, those that are
  /// done included.
  int toReview,
  int toLearn,
});

final hifzDayProvider = FutureProvider.autoDispose<HifzDay>((ref) async {
  final day = ref.watch(zadDayProvider);
  final zad = ref.watch(servicesProvider).zad;
  final (minutes, longest) = ref.watch(
    settingsProvider.select((s) => (s.zad.minutes, s.zad.longestGap)),
  );
  final hifz = await ref.watch(hifzProvider.future);
  final letters = hifz.byRef.isEmpty
      ? const <AyahRef, int>{}
      : await ref.watch(letterCountsProvider.future);
  final today = await zad.answers(day: day);
  final planner = DayPlanner(
    hifz: hifz,
    letters: letters,
    answers: await zad.answers(),
    minutes: minutes,
    ladder: ReviewLadder(longest: longest),
  );
  final left = planner.plan(day, today);
  final learned = {
    for (final answer in today)
      if (answer.recall == Recall.learned) answer.ref,
  };
  final reviewed = {for (final answer in today) answer.ref}..removeAll(learned);
  return (
    day: day,
    today: left,
    tomorrow: planner.plan(day.addDays(1), const []),
    answered: today.length,
    toReview: {...reviewed, ...left.review}.length,
    toLearn: {...learned, ...left.learn}.length,
  );
});

String rangeName(Formatter format, List<Surah> surahs, AyahRange range) =>
    format.ayahs(surahs[range.surah - 1], range.first, range.last);

extension HifzOfSurah on Hifz {
  SurahMemory memoryOf(Surah surah, ReviewLadder ladder, CivilDate day) =>
      SurahMemory.of(
        bySurah[surah.number] ?? const [],
        ayahCount: surah.ayahCount,
        ladder: ladder,
        day: day,
      );

  /// How many verses of [surah] were learned at least once.
  int learnedIn(Surah surah) =>
      (bySurah[surah.number] ?? const []).where((a) => a.memory != null).length;
}

extension SurahMemoryName on SurahMemory {
  String nameIn(BuildContext context) => switch (this) {
    SurahMemory.notStarted => context.l10n.hifzNotStarted,
    SurahMemory.learning => context.l10n.hifzLearning,
    SurahMemory.needsReview => context.l10n.hifzNeedsReview,
    SurahMemory.firm => context.l10n.hifzFirm,
  };
}

/// Whether home has the way to memorizing.
final hasMemorizeTileProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(
    settingsProvider.select((s) => s.zad.isShown && s.zad.isOnHome),
  ),
);

/// The steps of today. Null until everything they need was read once.
final todayStepsProvider = Provider.autoDispose<List<TodayStep>?>((ref) {
  final (goal, withDhikr) = ref.watch(
    settingsProvider.select((s) => (s.quran.dailyGoal, s.zad.withDhikr)),
  );
  final progress = ref.watch(readingProgressProvider).value;
  final days = ref.watch(zadDaysProvider).value;
  final hifz = ref.watch(hifzDayProvider);
  if (progress == null || days == null || (hifz.isLoading && !hifz.hasValue)) {
    return null;
  }
  final day = hifz.value;
  final left = (day?.today.review.length ?? 0) + (day?.today.learn.length ?? 0);
  return todaySteps(
    done: days.on(ref.watch(zadDayProvider)),
    goal: goal,
    read: progress.today.length,
    answered: (day?.toReview ?? 0) + (day?.toLearn ?? 0) - left,
    left: left,
    withDhikr: withDhikr,
  );
});
