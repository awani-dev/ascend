import 'dart:async';
import 'dart:math';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/zad/domain/today_steps.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What there is to do today, and the days in a row. A tap opens the Zad page.
class TodayCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(settingsProvider.select((s) => s.quran.dailyGoal));
    final withDhikr = ref.watch(
      settingsProvider.select((s) => s.zad.withDhikr),
    );
    final progress = ref.watch(readingProgressProvider).value;
    final days = ref.watch(zadDaysProvider).value;
    final hifz = ref.watch(hifzDayProvider);
    // The card appears once, in its full height.
    if (progress == null ||
        days == null ||
        (hifz.isLoading && !hifz.hasValue)) {
      return const SizedBox.shrink();
    }
    final day = hifz.value;
    final left =
        (day?.today.review.length ?? 0) + (day?.today.learn.length ?? 0);
    final steps = todaySteps(
      done: days.on(ref.watch(zadDayProvider)),
      goal: goal,
      read: progress.today.length,
      answered: (day?.toReview ?? 0) + (day?.toLearn ?? 0) - left,
      left: left,
      withDhikr: withDhikr,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(context.push('/zad')),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
            child: Row(
              spacing: 14,
              children: [
                Expanded(
                  child: switch (steps) {
                    [] => const _NoSteps(),
                    [TodayStep(step: ZadStep.read)] => _Goal(
                      read: progress.today.length,
                      goal: goal,
                    ),
                    _ => _Steps(
                      steps: steps,
                      read: progress.today.length,
                      goal: goal,
                      hifz: day,
                    ),
                  },
                ),
                Icon(
                  Icons.chevron_right_outlined,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Without a goal and with nothing to review, the way to the Zad page is left.
class _NoSteps extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(context.l10n.zad, style: theme.textTheme.titleMedium),
        Text(
          context.l10n.zadLine,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The reading goal alone.
class _Goal extends ConsumerWidget {
  const new({required this.read, required this.goal});

  final int read;
  final int goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    return Row(
      spacing: 14,
      children: [
        ExcludeSemantics(
          child: _Ring(value: min(read / goal, 1), label: format.digits(read)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                l10n.versesToday(format.digits(read), format.digits(goal)),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              DaysInARow(ifNone: l10n.startStreak),
            ],
          ),
        ),
      ],
    );
  }
}

/// Each step in a row of its own below a line that they fill together.
class _Steps extends ConsumerWidget {
  const new({
    required this.steps,
    required this.read,
    required this.goal,
    required this.hifz,
  });

  final List<TodayStep> steps;
  final int read;
  final int goal;
  final HifzDay? hifz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final done = steps.where((s) => s.isDone).length;
    String name(ZadStep step) => switch (step) {
      ZadStep.read => l10n.readVerses(goal),
      ZadStep.review => switch ((hifz?.toReview ?? 0, hifz?.toLearn ?? 0)) {
        // The answers of the day are gone, but not that it was done.
        (0, 0) => l10n.memorize,
        (final review, final learn) => [
          if (review > 0) l10n.reviewVerses(review),
          if (learn > 0) l10n.learnVerses(learn),
        ].join(' · '),
      },
      ZadStep.dhikr => l10n.dhikrStep,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text(
              done == steps.length ? l10n.doneForToday : l10n.today,
              style: theme.textTheme.titleMedium,
            ),
            const DaysInARow(),
          ],
        ),
        const SizedBox(height: 10),
        Semantics(
          label: l10n.stepsDoneToday(
            format.digits(done),
            format.digits(steps.length),
          ),
          child: Row(
            spacing: 4,
            children: [
              for (final step in steps) Expanded(child: _Part(step.share)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final step in steps)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _StepRow(
              name: format.digits(name(step.step)),
              isDone: step.isDone,
              count: step.step == ZadStep.read
                  ? l10n.progressOf(
                      format.digits(min(read, goal)),
                      format.digits(goal),
                    )
                  : null,
            ),
          ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const new({required this.name, required this.isDone, required this.count});

  final String name;
  final bool isDone;

  /// How far it is, while it is open.
  final String? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      spacing: 10,
      children: [
        Icon(
          isDone ? Icons.check_circle_outlined : Icons.circle_outlined,
          size: 22,
          color: isDone ? colors.primary : colors.outline,
        ),
        Expanded(
          // Large text puts the count below the name.
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              Text(
                name,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isDone ? colors.onSurfaceVariant : colors.onSurface,
                ),
              ),
              if (count case final count? when !isDone)
                Text(
                  count,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The part of the line that belongs to one step.
class _Part extends ConsumerWidget {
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
        borderRadius: BorderRadius.circular(8),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
    ),
  );
}

/// How many days in a row have something done. A row that ended is not
/// mentioned. [ifNone] is for someone who has not begun yet.
class DaysInARow extends ConsumerWidget {
  const new({this.ifNone, super.key});
  final String? ifNone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final streak = ref.watch(daysInARowProvider);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    if (streak == 0) {
      final hasDays =
          ref.watch(zadDaysProvider).value?.steps.isNotEmpty ?? false;
      final text = hasDays ? context.l10n.carryOn : ifNone;
      return text == null ? const SizedBox.shrink() : Text(text, style: style);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(
          Icons.local_fire_department_outlined,
          size: 18,
          color: colors.primary,
        ),
        Flexible(
          child: Text(
            ref.formatter(context).digits(context.l10n.daysInARow(streak)),
            style: style,
          ),
        ),
      ],
    );
  }
}

class _Ring extends ConsumerWidget {
  const new({required this.value, required this.label});
  final double value;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SizedBox.square(
      dimension: 52,
      child: Stack(
        fit: StackFit.expand,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: Motion.of(context, Motion.long * 2),
            curve: Motion.curve,
            builder: (_, value, _) => CircularProgressIndicator(
              value: value,
              strokeWidth: 6 * ref.progressThickness,
              strokeCap: StrokeCap.round,
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: FittedBox(
              child: value >= 1
                  ? Icon(Icons.check_outlined, color: colors.primary)
                  : Text(label, style: theme.textTheme.titleLarge),
            ),
          ),
        ],
      ),
    );
  }
}
