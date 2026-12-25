import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/zad/domain/covered_words.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/review_plan.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/domain/zad_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The day that is being filled. It begins at Fajr, as for the athkar, so that
/// a session after midnight still belongs to the evening.
final Provider<CivilDate> zadDayProvider = athkarDayProvider;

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
  }

  Future<void> remove(Iterable<AyahRef> refs) async {
    await _zad.remove(refs);
    state = AsyncData(await _zad.hifz());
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
  }

  /// Everything for today was reviewed and learned.
  Future<void> finishDay() =>
      _zad.finish(ZadStep.review, ref.read(zadDayProvider));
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

  /// How many verses had an answer today.
  int answered,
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
  int lettersOf(AyahRef at) => letters[at] ?? _usualLetters;
  final today = await zad.answers(day: day);
  final pace = Pace.of(await zad.answers(), lettersOf);
  ReviewPlan plan(CivilDate day, List<HifzAnswer> done) => ReviewPlan(
    hifz: hifz,
    day: day,
    minutes: minutes,
    letters: lettersOf,
    ladder: ReviewLadder(longest: longest),
    pace: pace,
    today: done,
  );
  return (
    day: day,
    today: plan(day, today),
    tomorrow: plan(day.addDays(1), const []),
    answered: today.length,
  );
});

/// A verse has about this many letters.
const _usualLetters = 52;

/// "Al-Mulk 1–5", or only the name for the whole surah.
String rangeName(
  BuildContext context,
  Formatter format,
  List<Surah> surahs,
  AyahRange range,
) {
  final surah = surahs[range.surah - 1];
  final name = surah.name(context);
  if (range.first == 1 && range.last == surah.ayahCount) return name;
  return format.digits(
    range.first == range.last
        ? '$name ${range.first}'
        : '$name ${range.first}–${range.last}',
  );
}

/// What is left of [plan], such as "Review 5 verses".
List<String> hifzTasks(BuildContext context, ReviewPlan plan) => [
  if (plan.review.isNotEmpty) context.l10n.reviewVerses(plan.review.length),
  if (plan.learn.isNotEmpty) context.l10n.learnVerses(plan.learn.length),
];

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
