import 'dart:math';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/review_plan.dart';
import 'package:flutter_test/flutter_test.dart';

final _day = CivilDate(2026, 12, 25);
const _ladder = ReviewLadder();

Memory _memory(int step, {int due = 0, int last = -1}) =>
    Memory(step: step, due: _day.addDays(due), last: _day.addDays(last));

int _daysAfter(ReviewLadder ladder, Memory? memory, Recall recall) =>
    ladder.after(memory, recall, _day).due.differenceInDays(_day);

List<HifzAyah> _ayahs(int count, Memory? Function(int) memory) => [
  for (var i = 0; i < count; i++)
    HifzAyah(ref: (surah: 67, ayah: i + 1), place: i, memory: memory(i)),
];

void main() {
  group('the ladder', () {
    test('a new verse comes back the next day', () {
      expect(_daysAfter(_ladder, null, Recall.learned), 1);
    });

    test('each answer moves a verse as the plan says', () {
      List<int> days(Recall recall) => [
        for (var step = 0; step <= ReviewLadder.maxStep; step++)
          _daysAfter(_ladder, _memory(step), recall),
      ];
      expect(days(Recall.known), [2, 4, 7, 14, 30, 30, 30]);
      expect(days(Recall.hesitated), [1, 1, 2, 4, 7, 14, 14]);
      expect(days(Recall.helped), [1, 1, 1, 2, 4, 7, 7]);
    });

    test('the longest distance is kept, and going back is always felt', () {
      for (final longest in ReviewLadder.longestChoices) {
        final ladder = ReviewLadder(longest: longest);
        for (var step = 0; step <= ReviewLadder.maxStep; step++) {
          final memory = _memory(step);
          expect(
            _daysAfter(ladder, memory, Recall.known),
            lessThanOrEqualTo(longest),
          );
          if (step == 0) continue;
          final hesitated = _daysAfter(ladder, memory, Recall.hesitated);
          expect(hesitated, lessThan(ladder.gap(step)));
          expect(
            _daysAfter(ladder, memory, Recall.helped),
            lessThanOrEqualTo(hesitated),
          );
        }
      }
    });

    test('knowing a verse ahead of time changes nothing, a slip does', () {
      final early = _memory(4, due: 5);
      expect(_ladder.after(early, Recall.known, _day), same(early));
      expect(_ladder.after(early, Recall.helped, _day).step, 2);
    });

    test('verses known before are spread over a month', () {
      final days = [
        for (final memory in _ladder.knownBefore(564, _day))
          memory.due.differenceInDays(_day),
      ];
      expect(days.first, 1);
      expect(days.last, 30);
      expect(days, [...days]..sort());
      final perDay = <int, int>{};
      for (final day in days) {
        perDay[day] = (perDay[day] ?? 0) + 1;
      }
      expect(perDay.values.reduce(max), lessThanOrEqualTo(19));
      expect(_ladder.knownBefore(1, _day).single.due, _day.addDays(1));
    });
  });

  group('a clock that was changed', () {
    test('back by a day makes nothing due twice', () {
      final memory = _ladder.after(null, Recall.learned, _day);
      expect(memory.isDue(_day.addDays(-1)), isFalse);
      expect(memory.isDue(_day), isFalse);
      expect(memory.isDue(_day.addDays(1)), isTrue);
    });

    test('back by years does not lose the verse', () {
      final memory = _memory(5, due: 4000, last: 3970);
      expect(memory.isDue(_day), isTrue);
      expect(memory.daysOverdue(_day), 0);
      expect(_ladder.after(memory, Recall.known, _day).due, _day.addDays(30));
    });
  });

  group('a surah', () {
    SurahMemory of(Iterable<HifzAyah> ayahs, {int count = 30}) =>
        SurahMemory.of(ayahs, ayahCount: count, ladder: _ladder, day: _day);

    test('is not started while its verses only wait', () {
      expect(of(const []), SurahMemory.notStarted);
      expect(of(_ayahs(30, (_) => null)), SurahMemory.notStarted);
    });

    test('is firm once every verse is', () {
      expect(of(_ayahs(30, (_) => _memory(4))), SurahMemory.firm);
      expect(of(_ayahs(29, (_) => _memory(4))), SurahMemory.learning);
      expect(
        of(_ayahs(30, (i) => _memory(i == 7 ? 3 : 4))),
        SurahMemory.learning,
      );
    });

    test('needs review when more than a tenth of it waited too long', () {
      Memory late(int i, int count) => _memory(5, due: i < count ? -8 : 1);
      expect(of(_ayahs(30, (i) => late(i, 3))), SurahMemory.firm);
      expect(of(_ayahs(30, (i) => late(i, 4))), SurahMemory.needsReview);
    });

    test('a single missed day changes no star', () {
      for (var step = 0; step <= ReviewLadder.maxStep; step++) {
        expect(_ladder.isLate(_memory(step, due: -1), _day), isFalse);
      }
    });
  });

  test('adding leaves out what is there, and keeps the order', () {
    final hifz = Hifz(_ayahs(3, (_) => _memory(2)));
    final added = hifz.adding([
      (surah: 114, ayah: 1),
      (surah: 67, ayah: 2),
      (surah: 113, ayah: 1),
      (surah: 114, ayah: 1),
    ]);
    expect(
      [for (final a in added) (a.ref, a.place, a.memory)],
      [((surah: 114, ayah: 1), 3, null), ((surah: 113, ayah: 1), 4, null)],
    );
    expect(hifz.learnedCount, 3);
    expect(
      hifz.adding([(surah: 1, ayah: 1)], knownSince: _day).single.memory,
      isNotNull,
    );
  });

  test('a waiting verse that the user knows after all keeps its place', () {
    final hifz = Hifz(_ayahs(3, (i) => i == 0 ? _memory(5) : null));
    final verses = [for (var i = 1; i < 5; i++) (surah: 67, ayah: i)];
    expect(hifz.adding(verses).map((a) => a.ref.ayah), [4]);
    final known = hifz.adding(verses, knownSince: _day);
    expect(
      [for (final a in known) (a.ref.ayah, a.place)],
      [(2, 1), (3, 2), (4, 5)],
    );
    expect(known.every((a) => a.memory != null), isTrue);
  });

  test('a shorter longest distance brings everything back in time', () {
    final memory = _memory(6, due: 40, last: -20);
    expect(const ReviewLadder(longest: 60).isDue(memory, _day), isFalse);
    expect(_ladder.isDue(memory, _day), isFalse);
    expect(_ladder.dueOf(memory), _day.addDays(10));
    const short = ReviewLadder(longest: 14);
    expect(short.isDue(memory, _day), isTrue);
    expect(short.after(memory, Recall.known, _day).due, _day.addDays(14));
  });

  test('surahs and their verses are in the order of the Quran', () {
    final hifz = Hifz([
      for (final (place, ref) in [
        (surah: 114, ayah: 2),
        (surah: 114, ayah: 1),
        (surah: 67, ayah: 1),
      ].indexed)
        HifzAyah(ref: ref, place: place),
    ]);
    expect(hifz.bySurah.keys, [67, 114]);
    expect(hifz.bySurah[114]!.map((a) => a.ref.ayah), [1, 2]);
    expect(hifz.lastAdded!.ref, (surah: 67, ayah: 1));
  });

  test('slips are counted for each word', () {
    final ayah = _ayahs(1, (_) => null).single
        .remembered(_memory(0), slipped: [2, 2, 5])
        .remembered(_memory(0), slipped: [5]);
    expect(ayah.slips, {2: 1, 5: 2});
  });

  group('the plan of a day', () {
    // 40 letters are 12 seconds, so 50 verses fill ten minutes.
    ReviewPlan plan(
      List<HifzAyah> ayahs, {
      int minutes = 10,
      int letters = 40,
      List<HifzAnswer> today = const [],
    }) => ReviewPlan(
      hifz: Hifz(ayahs),
      day: _day,
      minutes: minutes,
      letters: (_) => letters,
      today: today,
    );
    HifzAnswer answer(int seconds, [Recall recall = Recall.known]) =>
        HifzAnswer(
          day: _day,
          ref: (surah: 1, ayah: 1),
          recall: recall,
          seconds: seconds,
        );

    test('has nothing without verses', () {
      expect(plan(const []).isDone, isTrue);
      expect(plan(_ayahs(5, (_) => _memory(1, due: 1))).isDone, isTrue);
    });

    test('new verses wait while reviews fill the time', () {
      final all = plan([
        ..._ayahs(80, (_) => _memory(1)),
        const HifzAyah(ref: (surah: 114, ayah: 1), place: 99),
      ]);
      expect(all.review, hasLength(50));
      expect(all.learn, isEmpty);
      expect(all.isEverythingDue, isFalse);
      expect(all.time, const Duration(minutes: 10));
    });

    test('new verses come in the order they were added, three a day', () {
      final waiting = [
        for (final (place, ayah) in [5, 4, 3, 2, 1].indexed)
          HifzAyah(ref: (surah: 114, ayah: ayah), place: place),
      ];
      expect([for (final r in plan(waiting).learn) r.ayah], [5, 4, 3]);
      expect(
        plan(waiting, today: [answer(60, Recall.learned)]).learn,
        hasLength(2),
      );
      expect(ReviewPlan.newAyahs(5), 2);
      expect(ReviewPlan.newAyahs(60), 18);
    });

    test('one verse more, if it is the last of a surah', () {
      List<HifzAyah> surah(int count) => [
        for (var i = 1; i <= count; i++)
          HifzAyah(ref: (surah: 112, ayah: i), place: i),
        const HifzAyah(ref: (surah: 113, ayah: 1), place: 9),
      ];
      expect(plan(surah(4)).learn, hasLength(4));
      expect(plan(surah(5)).learn, hasLength(3));
      // Also after three were learned, but never a verse of another surah.
      final learned = [
        for (var i = 1; i <= 3; i++)
          HifzAnswer(
            day: _day,
            ref: (surah: 112, ayah: i),
            recall: Recall.learned,
            seconds: 30,
          ),
      ];
      final left = surah(4).skip(3).toList();
      expect(plan(left, today: learned).learn, [(surah: 112, ayah: 4)]);
      expect(plan(surah(3).skip(3).toList(), today: learned).learn, isEmpty);
    });

    test('what suffers most comes first, then everything in its order', () {
      final ayahs = _ayahs(
        60,
        (i) => i < 10 ? _memory(5) : _memory(0, due: i > 30 ? -3 : 0),
      );
      final review = plan(ayahs).review;
      expect(review, hasLength(50));
      expect(review.first.ayah, 11);
      expect(review.last.ayah, 60);
      // Even the firmest verse has its turn when it waited long enough.
      final old = _ayahs(60, (i) => i == 0 ? _memory(5, due: -60) : _memory(0));
      expect(plan(old).review.first.ayah, 1);
    });

    test('the time already spent today counts', () {
      final ayahs = _ayahs(80, (_) => _memory(1));
      expect(plan(ayahs, today: [answer(300)]).review, hasLength(25));
      expect(plan(ayahs, today: [answer(600)]).isDone, isTrue);
    });

    test('a verse longer than the day still comes, by itself', () {
      final due = _ayahs(3, (_) => _memory(1));
      expect(plan(due, letters: 5000).review, hasLength(1));
      final waiting = _ayahs(3, (_) => null);
      expect(plan(waiting, letters: 1000).learn, hasLength(1));
      expect(plan(waiting, letters: 1000, today: [answer(301)]).learn, isEmpty);
    });
  });

  group('the pace', () {
    List<HifzAnswer> answers(int count, int Function(int) seconds) => [
      for (var i = 0; i < count; i++)
        HifzAnswer(
          day: _day,
          ref: (surah: 2, ayah: i + 1),
          recall: Recall.known,
          seconds: seconds(i),
        ),
    ];

    test('is the usual one until there are enough answers', () {
      expect(
        Pace.of(answers(19, (_) => 60), (_) => 50).perLetter,
        const Pace().perLetter,
      );
    });

    test('follows the user, and ignores a long break', () {
      final pace = Pace.of(answers(21, (i) => i == 0 ? 9999 : 30), (_) => 50);
      expect(pace.perLetter, const Duration(milliseconds: 600));
      expect(pace.toReview(100), const Duration(minutes: 1));
      expect(HifzAnswer.maxSeconds, 600);
    });

    test('stays within reason', () {
      for (final seconds in [1, 600]) {
        final pace = Pace.of(answers(30, (_) => seconds), (_) => 100);
        expect(pace.perLetter.inMilliseconds, inInclusiveRange(100, 1500));
      }
    });
  });

  group('a year of reviews', () {
    for (final (minutes, forgets) in [(5, 0.15), (10, 0.05), (10, 0.15)]) {
      test('keeps to $minutes minutes, forgetting $forgets', () {
        final chance = Random(1);
        const letters = 52;
        // The end of the Quran first, verse by verse.
        final hifz = Hifz([
          for (var i = 0; i < 5000; i++)
            HifzAyah(ref: (surah: 1 + i ~/ 100, ayah: 1 + i % 100), place: i),
        ]);
        const break_ = (from: 200, to: 221);
        var longestDay = Duration.zero;
        var daysWithWaiting = 0;
        for (var i = 0; i < 365; i++) {
          if (i >= break_.from && i < break_.to) continue;
          final day = _day.addDays(i);
          final plan = ReviewPlan(
            hifz: hifz,
            day: day,
            minutes: minutes,
            letters: (_) => letters,
          );
          if (plan.time > longestDay) longestDay = plan.time;
          // Well after the break, everything due is done again each day.
          if (i > break_.to + 60 && !plan.isEverythingDue) daysWithWaiting++;
          for (final ref in [...plan.review, ...plan.learn]) {
            final ayah = hifz.byRef[ref]!;
            final recall = chance.nextDouble() < forgets
                ? Recall.helped
                : Recall.known;
            hifz.byRef[ref] = ayah.remembered(
              _ladder.after(ayah.memory, recall, day),
            );
          }
        }
        expect(longestDay, lessThanOrEqualTo(Duration(minutes: minutes)));
        // One new verse takes about two minutes, so this is a steady year.
        expect(hifz.learnedCount, greaterThan(100));
        expect(daysWithWaiting, lessThan(20));
        final end = _day.addDays(365);
        final late = hifz.byRef.values.where(
          (a) => a.memory != null && _ladder.isLate(a.memory!, end),
        );
        expect(late.length, lessThan(hifz.learnedCount / 10));
        printOnFailure('${hifz.learnedCount} verses, ${late.length} late');
      });
    }
  });
}
