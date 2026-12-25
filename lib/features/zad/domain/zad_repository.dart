import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/milestone.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';

abstract interface class ZadRepository {
  /// Rows that cannot be read are left out, and stay stored.
  Future<Hifz> hifz();

  /// Adds [ayahs], or replaces those with the same verse.
  Future<void> save(Iterable<HifzAyah> ayahs);

  /// The answers stay, as they tell the pace of the user.
  Future<void> remove(Iterable<AyahRef> refs);

  /// Stores [answer] together with what it made of its verse.
  Future<void> saveAnswer(HifzAyah after, HifzAnswer answer);

  /// The answers of [day], or the last [limit], newest first.
  Future<List<HifzAnswer>> answers({CivilDate? day, int limit = 200});

  Future<ZadDays> days();
  Future<void> finish(ZadStep step, CivilDate day);

  /// Replaces a pause with the same first day.
  Future<void> pause(ZadPause pause);

  /// Ends the pause that [day] is in, so that [day] counts again.
  Future<void> resume(CivilDate day);

  /// The challenge the user has, if any.
  Future<ChallengeRun?> challenge();

  /// Takes the place of the one before, and ends it with null.
  Future<void> saveChallenge(ChallengeRun? run);

  /// When each was reached, by [Milestone.name].
  Future<Map<String, CivilDate>> milestones();

  /// Keeps the day that is already stored.
  Future<void> addMilestone(String name, CivilDate day);
}
