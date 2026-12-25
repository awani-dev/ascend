import 'dart:math';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/zad/domain/hifz.dart';

/// How fast the user recites, learned from their own answers.
final class Pace {
  const new([this.perLetter = _usual]);

  /// The middle of the last answers in [answers], so that one long break does
  /// not count. The usual pace, until there are enough of them.
  factory of(Iterable<HifzAnswer> answers, int Function(AyahRef) letters) {
    final perLetter = [
      for (final answer in answers)
        if (answer.recall != Recall.learned && answer.seconds > 0)
          answer.seconds * 1000 ~/ max(1, letters(answer.ref)),
    ]..sort();
    if (perLetter.length < _enoughAnswers) return const Pace();
    final middle = perLetter[perLetter.length ~/ 2];
    return Pace(
      Duration(
        milliseconds: middle.clamp(
          _usual.inMilliseconds ~/ 3,
          _usual.inMilliseconds * 5,
        ),
      ),
    );
  }

  /// An estimate: a calm recitation, with the time to uncover and to answer.
  static const _usual = Duration(milliseconds: 300);
  static const _enoughAnswers = 20;
  static const _shortest = Duration(seconds: 5);

  /// An estimate as well: a new verse is said about this many times.
  static const _timesToLearn = 8;

  final Duration perLetter;

  Duration toReview(int letters) {
    final time = perLetter * letters;
    return time < _shortest ? _shortest : time;
  }

  Duration toLearn(int letters) => toReview(letters) * _timesToLearn;
}

/// What is left to do today.
final class ReviewPlan {
  /// Chooses from [hifz] what fits into [minutes] on [day], after what was
  /// done in [today]. New verses come only when no review has to wait.
  factory({
    required Hifz hifz,
    required CivilDate day,
    required int minutes,
    required int Function(AyahRef) letters,
    ReviewLadder ladder = const ReviewLadder(),
    Pace pace = const Pace(),
    List<HifzAnswer> today = const [],
  }) {
    final spent = Duration(
      seconds: today.fold(0, (sum, answer) => sum + answer.seconds),
    );
    final budget = Duration(minutes: minutes);
    var time = Duration.zero;
    bool fits(Duration next) => spent + time + next <= budget;

    final due =
        <(HifzAyah, double)>[
          for (final ayah in hifz.byRef.values)
            if (ayah.memory case final memory? when ladder.isDue(memory, day))
              (ayah, ladder.urgency(memory, day)),
        ]..sort((a, b) {
          final byUrgency = b.$2.compareTo(a.$2);
          return byUrgency != 0 ? byUrgency : compareAyahs(a.$1.ref, b.$1.ref);
        });
    final review = <AyahRef>[];
    for (final (ayah, _) in due) {
      final next = pace.toReview(letters(ayah.ref));
      // The day always has a first verse, however long it is.
      final isFirst = today.isEmpty && review.isEmpty;
      if (!isFirst && !fits(next)) break;
      review.add(ayah.ref);
      time += next;
    }

    final learn = <AyahRef>[];
    if (review.length == due.length) {
      final learned = today.where((a) => a.recall == Recall.learned).length;
      final waiting = [
        for (final ayah in hifz.byRef.values)
          if (ayah.memory == null) ayah,
      ]..sort((a, b) => a.place.compareTo(b.place));
      var count = min(waiting.length, max(0, newAyahs(minutes) - learned));
      // Nobody likes to stop one verse before the end of a surah.
      if (count < waiting.length) {
        final surah = waiting[count].ref.surah;
        final isLast = !waiting
            .skip(count + 1)
            .any((a) => a.ref.surah == surah);
        final isBegun =
            waiting.take(count).any((a) => a.ref.surah == surah) ||
            today.any(
              (a) => a.recall == Recall.learned && a.ref.surah == surah,
            );
        if (isLast && isBegun) count++;
      }
      for (final ayah in waiting.take(count)) {
        final next = pace.toLearn(letters(ayah.ref));
        // Some verses take longer than a whole day has. They come alone, on a
        // day with little to review.
        final isFirst = learned == 0 && learn.isEmpty;
        final hasRoom = (spent + time) * 2 <= budget;
        if (!fits(next) && !(isFirst && hasRoom)) break;
        learn.add(ayah.ref);
        time += next;
      }
    }
    return ReviewPlan._(
      // Verses that belong together are said together.
      review: review..sort(compareAyahs),
      learn: learn,
      isEverythingDue: review.length == due.length,
      time: time,
    );
  }

  const new _({
    required this.review,
    required this.learn,
    required this.isEverythingDue,
    required this.time,
  });

  final List<AyahRef> review;
  final List<AyahRef> learn;

  /// Whether [review] has all that is due, and nothing waits for another day.
  final bool isEverythingDue;

  /// About how long [review] and [learn] take.
  final Duration time;

  bool get isDone => review.isEmpty && learn.isEmpty;

  /// About how many new verses there are in a day: three for ten minutes.
  static int newAyahs(int minutes) => max(1, (minutes * 3 / 10).round());
}

/// Makes the plan of any day, always by the same rules.
final class DayPlanner {
  /// [answers] are the last ones, which tell the pace of the user.
  new({
    required this._hifz,
    required this._letters,
    required List<HifzAnswer> answers,
    required this._minutes,
    required this._ladder,
  }) {
    _pace = Pace.of(answers, _lettersOf);
  }

  /// A verse has about this many letters.
  static const _usualLetters = 52;

  final Hifz _hifz;
  final Map<AyahRef, int> _letters;
  final int _minutes;
  final ReviewLadder _ladder;
  late final Pace _pace;

  int _lettersOf(AyahRef at) => _letters[at] ?? _usualLetters;

  /// What is left on [day] after [done].
  ReviewPlan plan(CivilDate day, List<HifzAnswer> done) => ReviewPlan(
    hifz: _hifz,
    day: day,
    minutes: _minutes,
    letters: _lettersOf,
    ladder: _ladder,
    pace: _pace,
    today: done,
  );
}
