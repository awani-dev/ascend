import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/zad/domain/today_steps.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The steps of today. Null until everything they need was read once.
final todayStepsProvider = Provider.autoDispose<List<TodayStep>?>((ref) {
  final (goal, withDhikr) = ref.watch(
    settingsProvider.select((s) => (s.quran.dailyGoal, s.zad.withDhikr)),
  );
  final progress = ref.watch(readingProgressProvider).value;
  final days = ref.watch(zadDaysProvider).value;
  final hifz = ref.watch(hifzDayProvider);
  if (progress == null || days == null || (hifz.isLoading && !hifz.hasValue)) {
    return null;
  }
  final day = hifz.value;
  final left = (day?.today.review.length ?? 0) + (day?.today.learn.length ?? 0);
  return todaySteps(
    done: days.on(ref.watch(zadDayProvider)),
    goal: goal,
    read: progress.today.length,
    answered: (day?.toReview ?? 0) + (day?.toLearn ?? 0) - left,
    left: left,
    withDhikr: withDhikr,
  );
});

/// One line that all steps of today fill together, each its own part.
class TodayLine extends ConsumerWidget {
  const new(this.steps, {super.key});
  final List<TodayStep> steps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return Semantics(
      label: context.l10n.stepsDoneToday(
        format.digits(steps.where((s) => s.isDone).length),
        format.digits(steps.length),
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final step in steps) Expanded(child: _StepBar(step.share)),
        ],
      ),
    );
  }
}

/// The part of the line that belongs to one step.
class _StepBar extends ConsumerWidget {
  const new(this.value);
  final double value;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value),
      duration: Motion.of(context, Motion.long * 2),
      curve: Motion.curve,
      builder: (context, value, _) => LinearProgressIndicator(
        value: value,
        minHeight: 6 * ref.progressThickness,
        borderRadius: Corners.bar,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
    ),
  );
}
