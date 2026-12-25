import 'dart:math';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';

/// How a verse went. The names are stored.
enum Recall { learned, helped, hesitated, known }

/// What is known about a verse that was learned once.
final class Memory {
  const new({required this.step, required this.due, required this.last});

  /// How far up the [ReviewLadder] it has come, from 0.
  final int step;

  /// The day on which it should be reviewed next.
  final CivilDate due;

  /// The day of the last answer.
  final CivilDate last;

  /// A day later than tomorrow cannot come from another time zone. The clock
  /// was wrong then, and waiting for that day could take years.
  bool _isFromWrongClock(CivilDate day) => last.differenceInDays(day) > 1;

  bool isDue(CivilDate day) =>
      due.compareTo(day) <= 0 || _isFromWrongClock(day);

  int daysOverdue(CivilDate day) =>
      _isFromWrongClock(day) ? 0 : max(0, day.differenceInDays(due));
}

/// A verse that the user memorizes, or wants to.
final class HifzAyah {
  const new({
    required this.ref,
    required this.place,
    this.memory,
    this.slips = const {},
  });

  final AyahRef ref;

  /// Verses are learned in the order in which they were added.
  final int place;

  /// Null while it waits to be learned.
  final Memory? memory;

  /// How often each word needed help, by its number in the verse from 0. The
  /// basmala before a surah does not count.
  final Map<int, int> slips;

  HifzAyah remembered(Memory memory, {Iterable<int> slipped = const []}) =>
      HifzAyah(
        ref: ref,
        place: place,
        memory: memory,
        slips: {
          ...slips,
          for (final word in slipped.toSet()) word: (slips[word] ?? 0) + 1,
        },
      );
}

/// One answer, kept to learn the pace of the user.
final class HifzAnswer {
  new({
    required this.day,
    required this.ref,
    required this.recall,
    required int seconds,
  }) : seconds = seconds.clamp(0, maxSeconds);

  /// More than this, and the phone was put down.
  static const maxSeconds = 600;

  final CivilDate day;
  final AyahRef ref;
  final Recall recall;
  final int seconds;
}

/// The growing distances between two reviews.
final class ReviewLadder {
  const new({this.longest = defaultLongest});

  static const defaultLongest = 30;
  static const longestChoices = [7, 14, 30, 60];

  static const _gaps = [1, 2, 4, 7, 14, 30, 60];

  /// A verse on this step was still known two weeks after it was learned.
  static const firmStep = 4;

  /// Where verses begin that the user knew before. One good answer makes them
  /// firm, and a bad one brings them back within days.
  static const _knownBeforeStep = firmStep - 1;

  static const maxStep = 6;

  /// No verse waits longer than this many days.
  final int longest;

  int gap(int step) => min(_gaps[step], longest);

  /// The day on which [memory] comes back. It may have been planned while the
  /// longest distance was longer than it is now.
  CivilDate dueOf(Memory memory) {
    final latest = memory.last.addDays(longest);
    return memory.due.compareTo(latest) > 0 ? latest : memory.due;
  }

  bool isDue(Memory memory, CivilDate day) =>
      memory.isDue(day) || dueOf(memory).compareTo(day) <= 0;

  /// The first step with the longest distance. Going back starts here, or it
  /// would change nothing.
  int get _top => _gaps.indexWhere((gap) => gap >= longest);

  /// What becomes of [memory] after an answer on [day]. It is null for a verse
  /// that was just learned.
  Memory after(Memory? memory, Recall recall, CivilDate day) {
    if (memory == null) return _at(0, day);
    // Knowing it ahead of time says little about how long it stays.
    if (recall == Recall.known && !isDue(memory, day)) return memory;
    final step = switch (recall) {
      Recall.learned => 0,
      Recall.helped => max(0, min(memory.step, _top) - 2),
      Recall.hesitated => max(0, min(memory.step, _top) - 1),
      Recall.known => min(memory.step + 1, maxStep),
    };
    return _at(step, day);
  }

  Memory _at(int step, CivilDate day) =>
      Memory(step: step, due: day.addDays(gap(step)), last: day);

  /// Over how many days verses are spread that the user knew before, so that
  /// they do not all come tomorrow.
  int get spread => min(longest, defaultLongest);

  /// [count] verses that the user knew before [day], in their order.
  List<Memory> knownBefore(int count, CivilDate day) {
    return [
      for (var i = 0; i < count; i++)
        Memory(
          step: _knownBeforeStep,
          due: day.addDays(1 + i * spread ~/ count),
          last: day,
        ),
    ];
  }

  /// How much a verse suffers from waiting. A day matters more to one that
  /// comes back tomorrow than to one that comes back next month.
  double urgency(Memory memory, CivilDate day) =>
      (1 + memory.daysOverdue(day)) / gap(memory.step);

  /// Whether a verse waited so long that it may be forgotten. A single day
  /// never is too long.
  bool isLate(Memory memory, CivilDate day) =>
      memory.daysOverdue(day) > max(1, gap(memory.step) ~/ 4);
}

/// How well a surah is known.
enum SurahMemory {
  notStarted,
  learning,
  needsReview,
  firm;

  /// Of a surah with [ayahCount] verses, of which [ayahs] are memorized or
  /// waiting.
  factory of(
    Iterable<HifzAyah> ayahs, {
    required int ayahCount,
    required ReviewLadder ladder,
    required CivilDate day,
  }) {
    final memories = [for (final ayah in ayahs) ?ayah.memory];
    if (memories.isEmpty) return notStarted;
    final late = memories.where((m) => ladder.isLate(m, day)).length;
    if (late * 10 > memories.length) return needsReview;
    return memories.length >= ayahCount &&
            memories.every((m) => m.step >= ReviewLadder.firmStep)
        ? firm
        : learning;
  }
}

/// Everything the user memorizes or wants to.
final class Hifz {
  new(Iterable<HifzAyah> ayahs)
    : byRef = {for (final ayah in ayahs) ayah.ref: ayah};

  final Map<AyahRef, HifzAyah> byRef;

  /// Verses learned at least once.
  int get learnedCount =>
      byRef.values.where((ayah) => ayah.memory != null).length;

  HifzAyah? get lastAdded => byRef.isEmpty
      ? null
      : byRef.values.reduce((a, b) => a.place > b.place ? a : b);

  /// The verses of each surah that has any, in the order of the Quran.
  late final Map<int, List<HifzAyah>> bySurah = () {
    final all = byRef.values.toList()
      ..sort((a, b) => compareAyahs(a.ref, b.ref));
    final surahs = <int, List<HifzAyah>>{};
    for (final ayah in all) {
      (surahs[ayah.ref.surah] ??= []).add(ayah);
    }
    return surahs;
  }();

  /// The entries for [refs], without those that are here already. With
  /// [knownSince] the user knew them before that day, also those that are here
  /// but still wait to be learned.
  List<HifzAyah> adding(
    Iterable<AyahRef> refs, {
    ReviewLadder ladder = const ReviewLadder(),
    CivilDate? knownSince,
  }) {
    final added = [
      for (final ref in {...refs})
        if (byRef[ref] case final here
            when here == null || (knownSince != null && here.memory == null))
          ref,
    ];
    final memories = knownSince == null
        ? null
        : ladder.knownBefore(added.length, knownSince);
    final next = byRef.values.fold(0, (next, a) => max(next, a.place + 1));
    return [
      for (final (index, ref) in added.indexed)
        HifzAyah(
          ref: ref,
          place: byRef[ref]?.place ?? next + index,
          memory: memories?[index],
        ),
    ];
  }
}
