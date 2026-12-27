import 'package:ascend/core/hadith.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';

/// The words of each challenge.
extension ChallengeTexts on AppLocalizations {
  String challengeName(Challenge challenge) => switch (challenge) {
    Challenge.kahf => challengeKahf,
    Challenge.baqara => challengeBaqara,
    Challenge.mulk => challengeMulk,
    Challenge.juzAmma => challengeJuzAmma,
    Challenge.month => challengeMonth,
    Challenge.ramadan => challengeRamadan,
    Challenge.steady => challengeSteady,
    Challenge.firm => challengeFirm,
    Challenge.mornings => challengeMornings,
  };

  String challengeTask(Challenge challenge) => switch (challenge) {
    Challenge.kahf => challengeKahfTask,
    Challenge.baqara => challengeBaqaraTask,
    Challenge.mulk => challengeMulkTask,
    Challenge.juzAmma => challengeJuzAmmaTask,
    Challenge.month => challengeMonthTask,
    Challenge.ramadan => challengeRamadanTask,
    Challenge.steady => challengeSteadyTask,
    Challenge.firm => challengeFirmTask,
    Challenge.mornings => challengeMorningsTask,
  };

  String challengeBasis(Challenge challenge) =>
      challenge.isNarrated ? narrated : yourOwnGoal;

  /// What is narrated about it or beside it, and where.
  ({String text, String source, HadithReference reference})? challengeNarration(
    Challenge challenge,
  ) => switch (challenge) {
    Challenge.kahf => (
      text: hadithKahf,
      source: hadithKahfSource,
      reference: const HadithReference.muslim(809),
    ),
    Challenge.baqara => (
      text: hadithLastTwo,
      source: hadithLastTwoSource,
      reference: const HadithReference.bukhari(5009),
    ),
    Challenge.mulk => (
      text: hadithMulk,
      source: hadithMulkSource,
      reference: const HadithReference(
        'sunnah.com/tirmidhi:2891',
        grade: HadithGrade.hasan,
        by: HadithScholar.albani,
      ),
    ),
    Challenge.month => (
      text: hadithMonth,
      source: hadithMonthSource,
      reference: const HadithReference.bukhari(5054),
    ),
    Challenge.ramadan => (
      text: hadithRamadan,
      source: hadithRamadanSource,
      reference: const HadithReference.bukhari(1902),
    ),
    Challenge.steady => (
      text: hadithConstant,
      source: hadithConstantSource,
      reference: const HadithReference.bukhari(6464),
    ),
    Challenge.juzAmma || Challenge.firm || Challenge.mornings => null,
  };
}
