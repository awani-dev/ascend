import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/zad/data/sqlite_zad_repository.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/milestone.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = CivilDate(2026, 3, 10);

/// 114 surahs of 3 verses.
final _surahs = [
  for (var i = 1; i <= 114; i++)
    Surah(
      number: i,
      nameArabic: 'س$i',
      nameLatin: 'S$i',
      meaning: '',
      ayahCount: 3,
      isMeccan: true,
    ),
];

/// Every verse of [surah], known since [since].
Iterable<HifzAyah> _known(int surah, {int step = 4, CivilDate? since}) => [
  for (var ayah = 1; ayah <= 3; ayah++)
    HifzAyah(
      ref: (surah: surah, ayah: ayah),
      place: surah * 10 + ayah,
      memory: Memory(
        step: step,
        due: (since ?? _today).addDays(7),
        last: since ?? _today,
      ),
    ),
];

({int done, int total}) _progress(
  ChallengeRun run, {
  Hifz? hifz,
  ZadDays? days,
  int read = 0,
}) => run.progress(
  surahs: _surahs,
  hifz: hifz ?? Hifz(const []),
  ladder: const ReviewLadder(),
  day: _today,
  zadDays: days ?? ZadDays(),
  versesRead: read,
);

Map<Milestone, CivilDate?> _reached({
  Iterable<HifzAyah> hifz = const [],
  int readings = 0,
  ZadDays? days,
}) => Milestone.reached(
  hifz: Hifz(hifz),
  surahs: _surahs,
  juz: [for (var i = 0; i < 30; i++) (surah: i == 29 ? 78 : i + 1, ayah: 1)],
  readings: readings,
  days: days ?? ZadDays(),
);

void main() {
  test('every challenge to learn has its verses', () {
    expect(Challenge.kahf.verses(_surahs).last, (surah: 18, ayah: 10));
    expect(Challenge.baqara.verses(_surahs), [
      (surah: 2, ayah: 285),
      (surah: 2, ayah: 286),
    ]);
    expect(Challenge.mulk.verses(_surahs), hasLength(30));
    final amma = Challenge.juzAmma.verses(_surahs);
    expect(amma, hasLength(37 * 3));
    expect(amma.first, (surah: 78, ayah: 1));
    expect(Challenge.steady.verses(_surahs), isEmpty);
  });

  test('only two tasks are narrated', () {
    expect(Challenge.values.where((c) => c.isNarrated), [
      Challenge.kahf,
      Challenge.month,
    ]);
    // No reading of the whole Quran is shorter than a week.
    expect(Challenge.month.days, greaterThanOrEqualTo(7));
    expect(Challenge.month.hasOwnLength, isFalse);
  });

  test('a challenge is over after its days, and can be carried on', () {
    final run = ChallengeRun(
      challenge: Challenge.baqara,
      first: _today,
      days: 7,
    );
    expect(run.isOver(_today.addDays(6)), isFalse);
    expect(run.isOver(_today.addDays(7)), isTrue);
    expect(run.carryOn().isOver(_today.addDays(700)), isFalse);
    // One that counts days takes as long as it takes.
    final steady = ChallengeRun(
      challenge: Challenge.steady,
      first: _today,
      days: 30,
    );
    expect(steady.isOver(_today.addDays(700)), isFalse);
  });

  test('each kind measures what was done', () {
    final mulk = ChallengeRun(challenge: Challenge.mulk, first: _today);
    expect(_progress(mulk, hifz: Hifz(_known(67))), (done: 3, total: 30));

    final month = ChallengeRun(challenge: Challenge.month, first: _today);
    expect(_progress(month, read: 40), (done: 40, total: 342));

    final steady = ChallengeRun(
      challenge: Challenge.steady,
      first: _today,
      days: 30,
    );
    final days = ZadDays(
      steps: {
        _today.addDays(-1): {ZadStep.read},
        _today: {ZadStep.review},
        _today.addDays(2): {ZadStep.read},
      },
    );
    expect(_progress(steady, days: days), (done: 2, total: 30));

    var mornings = ChallengeRun(challenge: Challenge.mornings, first: _today);
    mornings = mornings.mark(_today).mark(_today);
    expect(_progress(mornings), (done: 1, total: 7));

    final firm = ChallengeRun(
      challenge: Challenge.firm,
      first: _today,
      surahs: const [112, 113],
    );
    final late = Hifz([
      ..._known(112),
      ..._known(113, since: _today.addDays(-90)),
    ]);
    expect(_progress(firm, hifz: late), (done: 1, total: 2));
  });

  test('a challenge is stored and read again', () async {
    final repository = SqliteZadRepository(openInMemoryUserDatabase());
    expect(await repository.challenge(), isNull);
    final run = ChallengeRun(
      challenge: Challenge.firm,
      first: _today,
      days: 7,
      surahs: const [112],
      marked: {_today},
    );
    await repository.saveChallenge(run);
    final read = (await repository.challenge())!;
    expect(read.toJson(), run.toJson());
    await repository.saveChallenge(null);
    expect(await repository.challenge(), isNull);
  });

  test('what this version does not know is passed over', () {
    expect(ChallengeRun.tryFromJson({'name': 'later'}), isNull);
    expect(
      ChallengeRun.tryFromJson({
        'name': 'later',
        'first': '2026-03-10',
        'days': 7,
        'surahs': <int>[],
        'marked': <String>[],
      }),
      isNull,
    );
    expect(Milestone.tryParse('later:1'), isNull);
    expect(Milestone.tryParse('juz:5'), const Milestone(MilestoneKind.juz, 5));
  });

  test('a surah counts once all of it is firm', () {
    expect(_reached(hifz: _known(1, step: 3)), isEmpty);
    expect(_reached(hifz: _known(1).take(2)), isEmpty);
    expect(_reached(hifz: _known(2)).keys, [
      const Milestone(MilestoneKind.surahs),
      // In this short Quran every surah but the last juz is a juz.
      const Milestone(MilestoneKind.juz),
    ]);
  });

  test('Juz Amma, readings and days in a row are marked', () {
    final reached = _reached(
      hifz: [for (var surah = 78; surah <= 114; surah++) ..._known(surah)],
      readings: 2,
      days: ZadDays(
        steps: {
          for (var ago = 0; ago < 8; ago++)
            _today.addDays(-ago): {ZadStep.read},
        },
      ),
    );
    expect(reached.keys, contains(const Milestone(MilestoneKind.juzAmma)));
    expect(reached.keys, contains(const Milestone(MilestoneKind.reading, 2)));
    // It is known on which day the row was a week long.
    expect(reached[const Milestone(MilestoneKind.days, 7)], _today.addDays(-1));
    expect(
      reached.keys,
      isNot(contains(const Milestone(MilestoneKind.days, 30))),
    );
  });

  test('a milestone keeps its first day', () async {
    final repository = SqliteZadRepository(openInMemoryUserDatabase());
    await repository.addMilestone('surahs:1', _today);
    await repository.addMilestone('surahs:1', _today.addDays(3));
    expect(await repository.milestones(), {'surahs:1': _today});
  });
}
