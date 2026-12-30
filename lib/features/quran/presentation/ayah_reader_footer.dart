import 'dart:math';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Today's verses towards the goal, and the streak.
class AyahReaderFooter extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(settingsProvider.select((s) => s.quran.dailyGoal));
    final progress = ref.watch(readingProgressProvider).value;
    final isShown = ref.watch(settingsProvider.select((s) => s.zad.isShown));
    if (goal == 0 || !isShown || progress == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final streak = ref.watch(daysInARowProvider);
    final style = theme.textTheme.labelLarge?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return ColoredBox(
      color: colors.surface,
      child: SafeArea(
        top: false,
        child: ReadableWidth(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: min(progress.today.length / goal, 1)),
                  duration: Motion.of(context, Motion.long),
                  curve: Motion.curve,
                  builder: (_, value, _) => ExcludeSemantics(
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: 6 * ref.progressThickness,
                      borderRadius: Corners.bar,
                      backgroundColor: colors.surfaceContainerHighest,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.versesToday(
                          format.digits(progress.today.length),
                          format.digits(goal),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: style,
                      ),
                    ),
                    if (streak > 0)
                      Semantics(
                        label: format.digits(l10n.daysInARow(streak)),
                        excludeSemantics: true,
                        child: Row(
                          children: [
                            Icon(
                              Icons.local_fire_department_outlined,
                              size: 20,
                              color: Hue.orange.of(context).ink,
                            ),
                            const SizedBox(width: 4),
                            Text(format.digits(streak), style: style),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
