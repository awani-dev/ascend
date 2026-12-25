import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/domain/reading_progress.dart';

abstract interface class QuranRepository {
  Future<List<Surah>> surahs();
  Future<List<QuranSegment>> segments();
  Future<List<Ayah>> ayahs(QuranSegment segment);

  /// All 240 hizb quarters. Quarter 1, 9, 17… begins a juz.
  Future<List<QuranDivision>> quarters();
  Future<List<Ayah>> search(String query, {int limit = 100});

  /// How many letters each verse has, to tell how long it takes to recite.
  Future<Map<AyahRef, int>> letterCounts();

  Future<List<QuranBookmark>> bookmarks();
  Future<void> addBookmark(QuranBookmark bookmark);
  Future<void> removeBookmark(AyahRef ref);

  Future<Readings> readings();

  /// Adds [reading], or replaces the one with its id.
  Future<void> saveReading(Reading reading);

  /// Makes [id] the reading that goes on next time.
  Future<void> chooseReading(int id);

  /// The verses read in it still belong to their days.
  Future<void> deleteReading(int id);

  /// How many verses were read in the current round of every reading, by id.
  Future<Map<int, int>> readCounts();

  /// Verses read in all readings, those that were deleted included. A verse
  /// counts once in each reading of the whole Quran.
  Future<int> versesRead();

  /// Different verses read from [day] on.
  Future<int> versesReadSince(CivilDate day);

  /// What was read in the current round of [reading], and on [day] in all.
  Future<ReadingProgress> progress(CivilDate day, Reading reading);

  /// Records [refs] as read on [day] in [round], and stores [reading] as it is
  /// afterwards.
  Future<void> saveRead(
    Reading reading,
    Iterable<AyahRef> refs, {
    required CivilDate day,
    required int round,
    required bool reachedGoal,
  });
}
