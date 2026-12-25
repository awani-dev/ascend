import 'dart:math';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';

/// How a challenge is measured.
enum ChallengeKind {
  /// Verses to memorize.
  learn,

  /// The whole Quran, read from the first day on.
  read,

  /// Days with one step done.
  steady,

  /// Surahs that needed review at the start.
  firm,

  /// Days on which the morning athkar were said.
  mornings,
}

/// The challenges. Their names are stored, and stand in shared links.
///
/// Look-alikes come with the exercise that they need.
enum Challenge {
  kahf(ChallengeKind.learn, days: 10, surah: 18, last: 10, isNarrated: true),
  baqara(ChallengeKind.learn, days: 7, surah: 2, first: 285, last: 286),
  mulk(ChallengeKind.learn, days: 30, surah: 67, last: 30),
  juzAmma(ChallengeKind.learn, surah: 78),
  month(ChallengeKind.read, days: 30, isNarrated: true),
  ramadan(ChallengeKind.read),
  steady(ChallengeKind.steady, days: 30),
  firm(ChallengeKind.firm, days: 7),
  mornings(ChallengeKind.mornings, days: 7);

  new(
    this.kind, {
    this.days,
    this.surah = 0,
    this.first = 1,
    this.last = 0,
    this.isNarrated = false,
  });

  final ChallengeKind kind;

  /// Days that are suggested for it: the time it has, or for those that count
  /// days, how many. Null when it has no number of days of its own.
  final int? days;

  /// Where the verses to learn begin. Juz Amma goes to the end of the Quran.
  final int surah;
  final int first;
  final int last;

  /// Whether the task itself is narrated, and not only something beside it.
  final bool isNarrated;

  /// The narrated month and the season cannot be changed.
  bool get hasOwnLength => days != null && this != Challenge.month;

  /// Whether it counts days, however long they take.
  bool get countsDays =>
      kind == ChallengeKind.steady || kind == ChallengeKind.mornings;

  /// The verses to learn. Empty for those that are not about learning.
  List<AyahRef> verses(List<Surah> surahs) => [
    if (kind == ChallengeKind.learn)
      if (this == Challenge.juzAmma)
        for (final s in surahs.skip(surah - 1))
          for (var ayah = 1; ayah <= s.ayahCount; ayah++)
            (surah: s.number, ayah: ayah)
      else
        for (var ayah = first; ayah <= last; ayah++) (surah: surah, ayah: ayah),
  ];

  String get link => 'ascend://open/zad/challenge/$name';
}

/// The challenge that the user has taken on.
final class ChallengeRun {
  const new({
    required this.challenge,
    required this.first,
    this.days,
    this.surahs = const [],
    this.marked = const {},
  });

  /// Null when [json] is not a challenge that this version knows.
  static ChallengeRun? tryFromJson(Object? json) {
    if (json case {
      'name': final String name,
      'first': final String first,
      'days': final int? days,
      'surahs': final List<Object?> surahs,
      'marked': final List<Object?> marked,
    }) {
      final challenge = Challenge.values.asNameMap()[name];
      if (challenge == null) return null;
      try {
        return ChallengeRun(
          challenge: challenge,
          first: CivilDate.parse(first),
          days: days,
          surahs: surahs.cast<int>().toList(),
          marked: {for (final day in marked) CivilDate.parse(day! as String)},
        );
      } on Object {
        return null;
      }
    }
    return null;
  }

  final Challenge challenge;
  final CivilDate first;

  /// The time it has, or how many days it counts. Null when there is no end,
  /// also after carrying on.
  final int? days;

  /// For [Challenge.firm], those that needed review at the start.
  final List<int> surahs;

  /// Days that count, where nothing else remembers them.
  final Set<CivilDate> marked;

  /// Whether the days for it have passed. The last one is [days] - 1 after the
  /// first.
  bool isOver(CivilDate day) => switch (days) {
    final days? when !challenge.countsDays =>
      first.addDays(days).compareTo(day) <= 0,
    _ => false,
  };

  /// How far it has come. [versesRead] are those read since [first].
  ({int done, int total}) progress({
    required List<Surah> surahs,
    required Hifz hifz,
    required ReviewLadder ladder,
    required CivilDate day,
    required ZadDays zadDays,
    required int versesRead,
  }) {
    switch (challenge.kind) {
      case ChallengeKind.learn:
        final verses = challenge.verses(surahs);
        return (
          done: verses.where((ref) => hifz.byRef[ref]?.memory != null).length,
          total: verses.length,
        );
      case ChallengeKind.read:
        final total = surahs.fold(0, (sum, s) => sum + s.ayahCount);
        return (done: min(versesRead, total), total: total);
      case ChallengeKind.steady || ChallengeKind.mornings:
        final total = days ?? challenge.days!;
        final counted = challenge.kind == ChallengeKind.mornings
            ? marked.length
            : zadDays.steps.keys.where((d) => d.compareTo(first) >= 0).length;
        return (done: min(counted, total), total: total);
      case ChallengeKind.firm:
        final late = needingReview(hifz, surahs, ladder, day).toSet();
        return (
          done: this.surahs.where((s) => !late.contains(s)).length,
          total: this.surahs.length,
        );
    }
  }

  /// The surahs whose star is light.
  static List<int> needingReview(
    Hifz hifz,
    List<Surah> surahs,
    ReviewLadder ladder,
    CivilDate day,
  ) => [
    for (final MapEntry(key: surah, value: ayahs) in hifz.bySurah.entries)
      if (SurahMemory.of(
            ayahs,
            ayahCount: surahs[surah - 1].ayahCount,
            ladder: ladder,
            day: day,
          ) ==
          SurahMemory.needsReview)
        surah,
  ];

  ChallengeRun carryOn() => ChallengeRun(
    challenge: challenge,
    first: first,
    surahs: surahs,
    marked: marked,
  );

  ChallengeRun mark(CivilDate day) => ChallengeRun(
    challenge: challenge,
    first: first,
    days: days,
    surahs: surahs,
    marked: {...marked, day},
  );

  Map<String, Object?> toJson() => {
    'name': challenge.name,
    'first': '$first',
    'days': days,
    'surahs': surahs,
    'marked': [for (final day in marked) '$day'],
  };
}
