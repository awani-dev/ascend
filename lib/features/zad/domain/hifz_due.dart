import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/quran_repository.dart';
import 'package:ascend/features/zad/domain/covered_words.dart';
import 'package:ascend/features/zad/domain/review_plan.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/domain/zad_repository.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';

/// The verses that come next, in a form that can be named in one line.
final class HifzDue {
  const new({
    required this.places,
    required this.count,
    required this.isReview,
    required this.time,
  });

  /// Null when nothing is left in [plan]. Reviews go before new verses.
  static HifzDue? of(ReviewPlan plan, List<Surah> surahs) {
    if (plan.isDone) return null;
    final isReview = plan.review.isNotEmpty;
    final verses = isReview ? plan.review : plan.learn;
    return HifzDue(
      places: [
        for (final range in rangesOf(verses))
          (
            surah: surahs[range.surah - 1],
            first: range.first,
            last: range.last,
          ),
      ],
      count: verses.length,
      isReview: isReview,
      time: plan.time,
    );
  }

  final List<({Surah surah, int first, int last})> places;
  final int count;

  /// Whether they are known already, or new.
  final bool isReview;

  /// About how long the whole day takes, new verses included.
  final Duration time;
}

/// Looks ahead at what will be due if nothing is done until then. Every
/// answer changes that, and then it is asked again.
final class HifzForecast {
  const new(this._zad, this._quran);

  final ZadRepository _zad;
  final QuranRepository _quran;

  /// What is due on the [count] days from [first]. A day that is done, paused
  /// or empty is missing.
  Future<Map<CivilDate, HifzDue>> days(
    CivilDate first,
    int count,
    ZadSettings settings,
  ) async {
    final hifz = await _zad.hifz();
    if (hifz.byRef.isEmpty) return const {};
    final days = await _zad.days();
    final surahs = await _quran.surahs();
    final planner = DayPlanner(
      hifz: hifz,
      letters: await _quran.letterCounts(),
      answers: await _zad.answers(),
      minutes: settings.minutes,
      ladder: settings.ladder,
    );
    final due = <CivilDate, HifzDue>{};
    for (var i = 0; i < count; i++) {
      final day = first.addDays(i);
      if (days.isPaused(day) || days.on(day).contains(ZadStep.review)) continue;
      final plan = planner.plan(day, await _zad.answers(day: day));
      if (HifzDue.of(plan, surahs) case final waiting?) due[day] = waiting;
    }
    return due;
  }
}
