import 'dart:async';
import 'dart:math';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// How many verses to read each day. At 0 there is no goal.
class DailyGoalTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final goal = ref.watch(settingsProvider.select((s) => s.quran.dailyGoal));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTile(
          label: l10n.dailyGoal,
          value: goal.toDouble(),
          format: (v) => v == 0
              ? l10n.noGoal
              : ref.formatter(context).digits(l10n.ayahCount(v.round())),
          min: 0,
          max: QuranSettings.maxDailyGoal.toDouble(),
          defaultValue: QuranSettings.defaultDailyGoal.toDouble(),
          onChanged: (v) => ref.change(
            (s) => s.copyWith(quran: s.quran.copyWith(dailyGoal: v.round())),
          ),
        ),
        Text(
          l10n.dailyGoalHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Today's goal and the streak in one line. A tap opens [_ReadingSheet].
class GoalCard extends ConsumerWidget {
  const new({required this.surahs, super.key});
  final List<Surah> surahs;

  Future<void> _open(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: _ReadingSheet(surahs: surahs),
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(settingsProvider.select((s) => s.quran.dailyGoal));
    final progress = ref.watch(readingProgressProvider).value;
    if (goal == 0 || progress == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final streak = progress.streak(ref.watch(todayProvider));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(_open(context)),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
            child: Row(
              spacing: 14,
              children: [
                ExcludeSemantics(
                  child: _Ring(
                    value: min(progress.today.length / goal, 1),
                    label: format.digits(progress.today.length),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.versesToday(
                          format.digits(progress.today.length),
                          format.digits(goal),
                        ),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        spacing: 4,
                        children: [
                          if (streak > 0)
                            Icon(
                              Icons.local_fire_department_outlined,
                              size: 18,
                              color: colors.primary,
                            ),
                          Expanded(
                            child: Text(
                              format.digits(
                                streak == 0
                                    ? l10n.startStreak
                                    : l10n.daysInARow(streak),
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_outlined,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The last seven days, the whole Quran, and the goal itself.
class _ReadingSheet extends ConsumerWidget {
  const new({required this.surahs});
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final today = ref.watch(todayProvider);
    final progress = ref.watch(readingProgressProvider).value;
    final total = surahs.fold(0, (sum, surah) => sum + surah.ayahCount);
    final weekday = DateFormat.E(context.languageCode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.yourReading,
          style: context.titleFont(theme.textTheme.headlineSmall),
        ),
        if (progress != null) ...[
          const SizedBox(height: 16),
          Text(
            format.digits(l10n.lastSevenDays),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var ago = 6; ago >= 0; ago--)
                  Expanded(
                    child: _Day(
                      label: weekday.format(today.addDays(-ago).asUtcMidnight),
                      isMet: progress.goalDays.contains(today.addDays(-ago)),
                      isToday: ago == 0,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            l10n.wholeQuran(
              format.digits(progress.read.length),
              format.digits(total),
            ),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : progress.read.length / total,
              minHeight: 8 * ref.progressThickness,
              borderRadius: BorderRadius.circular(8),
              backgroundColor: colors.surfaceContainerHighest,
            ),
          ),
          const SizedBox(height: 16),
        ],
        const DailyGoalTile(),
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

class _Day extends StatelessWidget {
  const new({required this.label, required this.isMet, required this.isToday});

  final String label;
  final bool isMet;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Column(
      children: [
        AnimatedContainer(
          duration: Motion.of(context, Motion.medium),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isMet ? colors.primary : colors.surfaceContainerHighest,
            border: isToday
                ? Border.all(color: colors.primary, width: 2)
                : null,
          ),
          child: isMet
              ? Icon(Icons.check_outlined, size: 18, color: colors.onPrimary)
              : null,
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isToday ? colors.onSurface : colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
