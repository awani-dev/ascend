import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:ascend/features/zad/domain/milestone.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final challengeProvider =
    AsyncNotifierProvider<ChallengeController, ChallengeRun?>(
      ChallengeController.new,
    );

/// The one challenge the user has taken on.
class ChallengeController extends AsyncNotifier<ChallengeRun?> {
  @override
  Future<ChallengeRun?> build() => ref.watch(servicesProvider).zad.challenge();

  Future<void> _set(ChallengeRun? run) async {
    await ref.read(servicesProvider).zad.saveChallenge(run);
    state = AsyncData(run);
  }

  /// Takes on [challenge] from today, in place of another one. Verses to learn
  /// go to those that are memorized.
  Future<void> start(Challenge challenge, int? days) async {
    final day = ref.read(zadDayProvider);
    final surahs = await ref.read(surahsProvider.future);
    final hifz = await ref.read(hifzProvider.future);
    final ladder = ref.read(settingsProvider).zad.ladder;
    final added = hifz.adding(challenge.verses(surahs), ladder: ladder);
    if (added.isNotEmpty) await ref.read(hifzProvider.notifier).save(added);
    await _set(
      ChallengeRun(
        challenge: challenge,
        first: day,
        days: challenge == Challenge.ramadan ? _daysOfRamadan(day) : days,
        surahs: challenge.kind == ChallengeKind.firm
            ? ChallengeRun.needingReview(hifz, surahs, ladder, day)
            : const [],
      ),
    );
  }

  /// The days of Ramadan that are left, [first] among them.
  int _daysOfRamadan(CivilDate first) {
    var days = 1;
    while (days < 30 &&
        ref.read(hijriOfDayProvider(first.addDays(days)))?.month == 9) {
      days++;
    }
    return days;
  }

  Future<void> stop() => _set(null);

  Future<void> carryOn() async {
    final run = await future;
    if (run != null) await _set(run.carryOn());
  }

  /// The morning athkar were finished.
  Future<void> markMorning() async {
    final run = await future;
    final day = ref.read(zadDayProvider);
    if (run?.challenge.kind == ChallengeKind.mornings &&
        !run!.marked.contains(day)) {
      await _set(run.mark(day));
    }
  }
}

/// How far the challenge has come. Null without one.
final challengeProgressProvider =
    FutureProvider.autoDispose<({int done, int total})?>((ref) async {
      final run = await ref.watch(challengeProvider.future);
      if (run == null) return null;
      final day = ref.watch(zadDayProvider);
      final ladder = ref.watch(settingsProvider.select((s) => s.zad)).ladder;
      final quran = ref.watch(servicesProvider).quran;
      // Continue reading changes what was read.
      ref.watch(readingProgressProvider);
      return run.progress(
        surahs: await ref.watch(surahsProvider.future),
        hifz: await ref.watch(hifzProvider.future),
        ladder: ladder,
        day: day,
        zadDays: await ref.watch(zadDaysProvider.future),
        versesRead: run.challenge.kind == ChallengeKind.read
            ? await quran.versesReadSince(run.first)
            : 0,
      );
    });

/// Every milestone with its day, the latest first. One that was newly reached
/// is written down here, and stays.
final milestonesProvider =
    FutureProvider.autoDispose<List<(Milestone, CivilDate)>>((ref) async {
      final zad = ref.watch(servicesProvider).zad;
      final today = ref.watch(zadDayProvider);
      final quarters = await ref.watch(quartersProvider.future);
      final reached = Milestone.reached(
        surahs: await ref.watch(surahsProvider.future),
        hifz: await ref.watch(hifzProvider.future),
        juz: quarters.length == 240
            ? [for (var i = 0; i < 30; i++) quarters[i * 8].start]
            : const [],
        readings: (await ref.watch(readingsProvider.future)).all
            .fold(0, (sum, reading) => sum + reading.round - 1),
        days: await ref.watch(zadDaysProvider.future),
      );
      final stored = {...await zad.milestones()};
      for (final MapEntry(key: milestone, value: day) in reached.entries) {
        if (stored.containsKey(milestone.name)) continue;
        stored[milestone.name] = day ?? today;
        await zad.addMilestone(milestone.name, day ?? today);
      }
      return [
        for (final MapEntry(key: name, value: day) in stored.entries)
          if (Milestone.tryParse(name) case final milestone?) (milestone, day),
      ]..sort((a, b) {
        final byDay = b.$2.compareTo(a.$2);
        return byDay != 0 ? byDay : b.$1.name.compareTo(a.$1.name);
      });
    });
