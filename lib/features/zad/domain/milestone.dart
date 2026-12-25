import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';

enum MilestoneKind {
  /// Surahs known by heart.
  surahs,
  juzAmma,

  /// Juz known by heart.
  juz,

  /// Readings of the whole Quran.
  reading,

  /// Days in a row.
  days,
}

/// A quiet mark of something that happened.
final class Milestone {
  const new(this.kind, [this.count = 1]);

  /// Null when [name] is not one that this version knows.
  static Milestone? tryParse(String name) {
    final [kind, ...rest] = name.split(':');
    final known = MilestoneKind.values.asNameMap()[kind];
    final count = int.tryParse(rest.firstOrNull ?? '1');
    return known == null || count == null || count < 1
        ? null
        : Milestone(known, count);
  }

  final MilestoneKind kind;
  final int count;

  /// What is stored.
  String get name => '${kind.name}:$count';

  static const surahSteps = [1, 5, 10];
  static const juzSteps = [1, 5, 10, 20, 30];
  static const daySteps = [7, 30, 100, 365];

  @override
  bool operator ==(Object other) =>
      other is Milestone && other.kind == kind && other.count == count;

  @override
  int get hashCode => Object.hash(kind, count);

  /// Those that [hifz], the readings and [days] have reached. A null day means
  /// that nothing tells when it was, so it is when it is first noticed. [juz]
  /// holds the first verse of each of the 30, in order.
  static Map<Milestone, CivilDate?> reached({
    required Hifz hifz,
    required List<Surah> surahs,
    required List<AyahRef> juz,
    required int readings,
    required ZadDays days,
  }) {
    bool isByHeart(AyahRef ref) =>
        (hifz.byRef[ref]?.memory?.step ?? 0) >= ReviewLadder.firmStep;
    var knownSurahs = 0;
    for (final surah in surahs) {
      if (Iterable.generate(
        surah.ayahCount,
        (i) => (surah: surah.number, ayah: i + 1),
      ).every(isByHeart)) {
        knownSurahs++;
      }
    }
    final knownJuz = <int>[];
    if (juz.length == 30 && surahs.length == 114) {
      final all = [
        for (final surah in surahs)
          for (var ayah = 1; ayah <= surah.ayahCount; ayah++)
            (surah: surah.number, ayah: ayah),
      ];
      for (var i = 0; i < 30; i++) {
        final from = all.indexOf(juz[i]);
        final to = i == 29 ? all.length : all.indexOf(juz[i + 1]);
        if (all.getRange(from, to).every(isByHeart)) knownJuz.add(i + 1);
      }
    }
    final sorted = days.steps.keys.toList()..sort();
    final streaks = <int, CivilDate>{};
    for (final day in sorted) {
      final length = days.streak(day);
      for (final step in daySteps) {
        if (length >= step) streaks.putIfAbsent(step, () => day);
      }
    }
    return {
      for (final step in surahSteps)
        if (knownSurahs >= step) Milestone(MilestoneKind.surahs, step): null,
      if (knownJuz.contains(30)) const Milestone(MilestoneKind.juzAmma): null,
      for (final step in juzSteps)
        if (knownJuz.length >= step) Milestone(MilestoneKind.juz, step): null,
      for (var i = 1; i <= readings; i++)
        Milestone(MilestoneKind.reading, i): null,
      for (final MapEntry(:key, :value) in streaks.entries)
        Milestone(MilestoneKind.days, key): value,
    };
  }
}
