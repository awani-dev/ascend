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
  ({String text, String source})? challengeNarration(Challenge challenge) =>
      switch (challenge) {
        Challenge.kahf => (text: hadithKahf, source: hadithKahfSource),
        Challenge.baqara => (text: hadithLastTwo, source: hadithLastTwoSource),
        Challenge.mulk => (text: hadithMulk, source: hadithMulkSource),
        Challenge.month => (text: hadithMonth, source: hadithMonthSource),
        Challenge.ramadan => (text: hadithRamadan, source: hadithRamadanSource),
        Challenge.steady => (
          text: hadithConstant,
          source: hadithConstantSource,
        ),
        Challenge.juzAmma || Challenge.firm || Challenge.mornings => null,
      };
}
