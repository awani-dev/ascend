import 'dart:async';
import 'dart:math';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/zad/domain/today_steps.dart';
import 'package:ascend/features/zad/domain/zad_day.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/pause_tile.dart';
import 'package:ascend/features/zad/presentation/today_line.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What there is to do today, and the days in a row. Each row opens its own
/// task. The way to memorizing is there also when nothing is due.
class TodayCard extends ConsumerWidget {
  const new({required this.surahs, this.opensZad = true, super.key});

  final List<Surah> surahs;

  /// Whether the top of the card leads to the Zad page.
  final bool opensZad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final goal = ref.watch(settingsProvider.select((s) => s.quran.dailyGoal));
    final read = ref.watch(readingProgressProvider).value?.today.length;
    final steps = ref.watch(todayStepsProvider);
    // The card appears once, in its full height.
    if (read == null || steps == null) return const SizedBox.shrink();
    final isPaused = ref.watch(pauseProvider) != null;
    final top = switch (steps) {
      _ when isPaused => const PausedNotice(),
      [] => opensZad ? const _NoSteps() : null,
      // The Zad page has the days in a row above its weeks.
      _ => _Top(steps, hasDays: opensZad),
    };
    TodayStep? step(ZadStep wanted) =>
        isPaused ? null : steps.where((s) => s.step == wanted).firstOrNull;
    final counts = step(ZadStep.dhikr) == null
        ? null
        : ref.watch(tasbeehProvider).value;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (top != null)
            InkWell(
              onTap: opensZad ? () => unawaited(context.push('/zad')) : null,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 12, 8),
                child: Row(
                  spacing: 12,
                  children: [
                    Expanded(child: top),
                    if (opensZad) const _Chevron(),
                  ],
                ),
              ),
            ),
          if (step(ZadStep.read) case final step?)
            _StepRow(
              step: step,
              name: format.digits(l10n.readVerses(goal)),
              count: l10n.progressOf(
                format.digits(min(read, goal)),
                format.digits(goal),
              ),
              onTap: () => continueReading(context),
            ),
          _MemorizeRow(step: step(ZadStep.review), surahs: surahs),
          if (step(ZadStep.dhikr) case final step?)
            _StepRow(
              step: step,
              name: l10n.dhikrStep,
              onTap: () => openCounter(context, counts),
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Icon(
    Icons.chevron_right_outlined,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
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

/// The days in a row, and a line that the steps below fill together.
class _Top extends StatelessWidget {
  const new(this.steps, {required this.hasDays});
  final List<TodayStep> steps;
  final bool hasDays;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(
            steps.every((step) => step.isDone)
                ? context.l10n.doneForToday
                : context.l10n.today,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (hasDays) const DaysInARow(),
        ],
      ),
      TodayLine(steps),
    ],
  );
}

/// What is due to review or to learn, or else the surah it is about.
class _MemorizeRow extends ConsumerWidget {
  const new({required this.step, required this.surahs});

  /// Null when nothing is due and nothing was.
  final TodayStep? step;
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hifz = ref.watch(hifzProvider).value;
    final day = ref.watch(hifzDayProvider).value;
    if (hifz == null || day == null) return const SizedBox.shrink();
    // The surah that comes next, or the one that was added last.
    final at =
        [...day.today.review, ...day.today.learn].firstOrNull ??
        hifz.lastAdded?.ref;
    final surah = at == null ? null : surahs[at.surah - 1];
    final due = [
      if (step != null && day.toReview > 0) l10n.reviewVerses(day.toReview),
      if (step != null && day.toLearn > 0) l10n.learnVerses(day.toLearn),
    ];
    return _StepRow(
      step: step,
      name: l10n.memorize,
      detail: ref
          .formatter(context)
          .digits(
            due.isNotEmpty
                ? due.join(' · ')
                : surah == null
                ? l10n.memorizeNone
                : [
                    surah.name(context),
                    l10n.ofVerses(
                      '${hifz.learnedIn(surah)}',
                      '${surah.ayahCount}',
                    ),
                  ].join(' · '),
          ),
      onTap: () => unawaited(context.push('/zad/hifz')),
    );
  }
}

/// One thing to do, with whether it is done. A tap leads to it.
class _StepRow extends StatelessWidget {
  const new({
    required this.step,
    required this.name,
    required this.onTap,
    this.detail,
    this.count,
  });

  /// Null for a way that is not a step of today.
  final TodayStep? step;
  final String name;
  final String? detail;

  /// How far it is, while it is open.
  final String? count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final isDone = step?.isDone ?? false;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 12, 6),
          child: Row(
            spacing: 12,
            children: [
              Icon(
                step == null
                    ? Icons.school_outlined
                    : isDone
                    ? Icons.check_circle_outlined
                    : Icons.circle_outlined,
                semanticLabel: isDone ? context.l10n.doneToday : null,
                size: 22,
                color: isDone
                    ? colors.primary
                    : step == null
                    ? colors.onSurfaceVariant
                    : colors.outline,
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
                        color: isDone ? colors.onSurfaceVariant : null,
                      ),
                    ),
                    if (count case final count? when !isDone)
                      Text(count, style: muted),
                    if (detail case final detail?)
                      SizedBox(
                        width: double.infinity,
                        child: Text(detail, style: muted),
                      ),
                  ],
                ),
              ),
              const _Chevron(),
            ],
          ),
        ),
      ),
    );
  }
}

/// How many days in a row have something done. A row that ended is not
/// mentioned.
class DaysInARow extends ConsumerWidget {
  const new({super.key});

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
      return hasDays
          ? Text(context.l10n.carryOn, style: style)
          : const SizedBox.shrink();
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
