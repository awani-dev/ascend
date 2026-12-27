import 'package:ascend/core/hadith.dart';

/// The same words in Arabic, English and French. Other languages show the
/// English ones.
typedef LocalizedWords = ({String ar, String en, String fr});

extension LocalizedWordsOf on LocalizedWords {
  String of(String language) => switch (language) {
    'ar' => ar,
    'fr' => fr,
    _ => en,
  };
}

/// `latin` spells the sound of `arabic` in Latin letters.
typedef TasbeehStep = ({
  String arabic,
  String latin,
  LocalizedWords meaning,
  int? times,
});

enum TasbeehKind { beforeSleep, single }

final class Tasbeeh {
  const new({
    required this.id,
    required this.steps,
    required this.virtue,
    required this.source,
    required this.reference,
    this.name,
    this.kind = TasbeehKind.single,
    this.isAlsoMorning = false,
    this.virtueIsNote = false,
  });

  /// Stable: counts are stored under it.
  final String id;
  final TasbeehKind kind;

  /// A short name for lists, or null when [kind] says it.
  final LocalizedWords? name;
  final List<TasbeehStep> steps;

  /// What the narration says, in short. That is its reward, unless
  /// [virtueIsNote].
  final LocalizedWords virtue;
  final bool virtueIsNote;
  final LocalizedWords source;
  final HadithReference reference;

  /// The morning athkar have the same words, number and narration, so both
  /// places share one count. Where only the words are the same, and another
  /// narration gives the number, each place keeps its own.
  final bool isAlsoMorning;

  /// Repetitions in one round, or null when no number is narrated.
  int? get narratedTotal => steps.any((s) => s.times == null)
      ? null
      : steps.fold<int>(0, (sum, s) => sum + s.times!);

  /// The step reached after [count] repetitions in this round, and how many of
  /// that step are done.
  ({TasbeehStep step, int done}) at(int count) {
    var left = count;
    for (final step in steps) {
      final times = step.times;
      if (times == null || left < times) return (step: step, done: left);
      left -= times;
    }
    return (step: steps.last, done: steps.last.times!);
  }
}
