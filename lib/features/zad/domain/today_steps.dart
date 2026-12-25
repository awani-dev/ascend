import 'package:ascend/features/zad/domain/zad_day.dart';

/// One of the things to do today.
final class TodayStep {
  const new(this.step, {required this.isDone, required this.share});

  final ZadStep step;
  final bool isDone;

  /// How much of it is done, from 0 to 1.
  final double share;
}

/// The steps that the user has today, in their order. What they do not use
/// does not appear, and nothing waits for a review when none is due.
List<TodayStep> todaySteps({
  required Set<ZadStep> done,
  required int goal,
  required int read,
  required int answered,
  required int left,
  required bool withDhikr,
}) {
  TodayStep at(ZadStep step, int count, int of) {
    final isDone = done.contains(step) || (count > 0 && count >= of);
    return TodayStep(step, isDone: isDone, share: isDone ? 1 : count / of);
  }

  return [
    if (goal > 0) at(ZadStep.read, read, goal),
    if (answered + left > 0 || done.contains(ZadStep.review))
      at(ZadStep.review, answered, answered + left),
    if (withDhikr) at(ZadStep.dhikr, 0, 1),
  ];
}
