import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/quran/domain/quran.dart' show foldArabic;

/// The counts of one day, which begins at Fajr as for the athkar, and the
/// user's own goals for texts without a narrated number.
final class TasbeehCounts {
  const new({
    required this.day,
    this.counts = const {},
    this.goals = const {},
    this.last,
  });

  final CivilDate day;
  final Map<String, int> counts;
  final Map<String, int> goals;

  /// The id of the text counted last.
  final String? last;

  /// The text to go on with.
  Tasbeeh get current => tasbeehList.firstWhere(
    (item) => item.id == last,
    orElse: () => tasbeehList.first,
  );

  int of(Tasbeeh item) => counts[item.id] ?? 0;

  /// Repetitions in one round, or null to count without end.
  int? roundOf(Tasbeeh item) => item.narratedTotal ?? goals[item.id];

  /// Counts clear each day. Goals stay.
  TasbeehCounts on(CivilDate today) =>
      today == day ? this : TasbeehCounts(day: today, goals: goals, last: last);

  /// Where the round of [item] stands. A finished round stays full until the
  /// next count starts another.
  ({TasbeehStep step, int shown, int? target, double? fraction}) progress(
    Tasbeeh item,
  ) {
    final count = of(item);
    final round = roundOf(item);
    final position = round == null || count == 0
        ? count
        : (count - 1) % round + 1;
    final isNarrated = item.narratedTotal != null;
    final (:step, :done) = item.at(isNarrated ? position : 0);
    return (
      step: step,
      shown: isNarrated ? done : position,
      target: isNarrated ? step.times : round,
      fraction: round == null ? null : position / round,
    );
  }

  /// How far each phrase of the round of [item] is, from 0 to 1. Empty when
  /// there is no round.
  List<double> phraseFractions(Tasbeeh item) {
    final fraction = progress(item).fraction;
    if (fraction == null) return const [];
    if (item.steps.length == 1) return [fraction];
    final round = roundOf(item)!;
    var left = (fraction * round).round();
    return [
      for (final step in item.steps)
        () {
          final done = left.clamp(0, step.times!);
          left -= done;
          return done / step.times!;
        }(),
    ];
  }

  TasbeehCounts withCount(Tasbeeh item, int count) =>
      withShared(item, count).withLast(item);

  /// A count made in the morning athkar. The counter still goes on with the
  /// dhikr that was last counted there.
  TasbeehCounts withShared(Tasbeeh item, int count) => TasbeehCounts(
    day: day,
    counts: {...counts, item.id: count < 0 ? 0 : count},
    goals: goals,
    last: last,
  );

  /// Makes [item] the one to go on with.
  TasbeehCounts withLast(Tasbeeh item) =>
      TasbeehCounts(day: day, counts: counts, goals: goals, last: item.id);

  /// What the next repetition of [item] finishes.
  HapticCue cueAfter(Tasbeeh item) {
    final round = roundOf(item);
    if (round == null) return HapticCue.count;
    final position = of(item) % round + 1;
    if (position == round) return HapticCue.complete;
    return item.narratedTotal != null && item.at(position).done == 0
        ? HapticCue.milestone
        : HapticCue.count;
  }

  TasbeehCounts withGoal(Tasbeeh item, int? goal) => TasbeehCounts(
    day: day,
    counts: counts,
    goals: {
      for (final e in goals.entries)
        if (e.key != item.id) e.key: e.value,
      item.id: ?goal,
    },
    last: last,
  );
}

/// The counters that share their count with one of [morning], by the id of the
/// dhikr there.
Map<int, Tasbeeh> sharedCounters(List<Dhikr> morning) => {
  for (final item in tasbeehList)
    if (item.isAlsoMorning)
      for (final dhikr in morning)
        if (dhikr.repeat == item.narratedTotal &&
            _letters(dhikr.arabic) == _letters(item.steps.single.arabic))
          dhikr.id: item,
};

/// The two sources differ in marks and commas only.
String _letters(String arabic) =>
    foldArabic(arabic).replaceAll(RegExp('[^\u0621-\u064A]'), '');

abstract interface class TasbeehRepository {
  Future<TasbeehCounts?> load();
  Future<void> save(TasbeehCounts counts);
}
