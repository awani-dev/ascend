import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';

/// Something worth telling the reader about.
sealed class ReadingEvent {
  const new();
}

final class GoalReached extends ReadingEvent {
  const new(this.streak);

  /// Days in a row, this one included.
  final int streak;
}

final class SurahFinished extends ReadingEvent {
  const new(this.surah);
  final int surah;
}

final class QuranFinished extends ReadingEvent {
  const new();
}

/// What the user has read. Every verse counts once a day towards the goal, and
/// once towards the whole Quran until all of it is read.
final class ReadingProgress {
  new({
    this.round = 1,
    this.read = const {},
    this.today = const {},
    this.goalDays = const {},
  });

  /// Which reading of the whole Quran this is, from 1.
  final int round;

  /// Verses read in this [round].
  final Set<AyahRef> read;
  final Set<AyahRef> today;

  /// Days on which the goal of that day was reached. Changing the goal later
  /// does not take them away.
  final Set<CivilDate> goalDays;

  late final Map<int, int> _bySurah = () {
    final counts = <int, int>{};
    for (final ref in read) {
      counts[ref.surah] = (counts[ref.surah] ?? 0) + 1;
    }
    return counts;
  }();

  int readIn(int surah) => _bySurah[surah] ?? 0;

  /// Days in a row up to [day]. A goal still open today breaks nothing.
  int streak(CivilDate day) {
    var at = goalDays.contains(day) ? day : day.addDays(-1);
    var length = 0;
    while (goalDays.contains(at)) {
      length++;
      at = at.addDays(-1);
    }
    return length;
  }

  /// After reading [refs] on [day], and what that achieved. A [goal] of 0
  /// means that there is none.
  (ReadingProgress, List<ReadingEvent>) after(
    Iterable<AyahRef> refs, {
    required CivilDate day,
    required int goal,
    required List<Surah> surahs,
  }) {
    final now = ReadingProgress(
      round: round,
      read: {...read, ...refs},
      today: {...today, ...refs},
      goalDays: goalDays,
    );
    final reachesGoal =
        goal > 0 && now.today.length >= goal && !goalDays.contains(day);
    final finished = [
      for (final surah in surahs)
        if (readIn(surah.number) < surah.ayahCount &&
            now.readIn(surah.number) >= surah.ayahCount)
          SurahFinished(surah.number),
    ];
    final total = surahs.fold(0, (sum, surah) => sum + surah.ayahCount);
    final isWhole = total > 0 && now.read.length >= total;
    final result = ReadingProgress(
      round: isWhole ? round + 1 : round,
      read: isWhole ? const {} : now.read,
      today: now.today,
      goalDays: reachesGoal ? {...goalDays, day} : goalDays,
    );
    return (
      result,
      [
        if (isWhole) const QuranFinished() else ...finished,
        if (reachesGoal) GoalReached(result.streak(day)),
      ],
    );
  }
}

/// How long a verse must stay in view to count as read. Far quicker than
/// reciting it, but long enough that flicking through does not count.
Duration timeToRead(String text) =>
    Duration(milliseconds: (foldArabic(text).length * 35).clamp(1200, 8000));
