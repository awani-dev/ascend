import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/moon/presentation/moon_screen.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Today's Hijri date with tonight's moon. Opens the calendar, whose first card
/// leads on to the moon.
class HijriDateButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final hijri = ref.watch(hijriTodayProvider);
    final moon = ref.watch(moonOfDayProvider(ref.watch(todayProvider)));
    return Semantics(
      button: true,
      value:
          '${format.moonPhase(moon.phase)}, '
          '${format.percent(moon.light.lit)}',
      child: Tooltip(
        message: l10n.calendar,
        child: InkWell(
          borderRadius: Corners.field,
          onTap: () => unawaited(context.push('/calendar')),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.sm,
              children: [
                MoonDisc(
                  cycle: moon.light.cycle,
                  size: 30,
                  isSouthern: ref.watch(isSouthernProvider),
                  shade: Sky.night.horizon,
                ),
                Flexible(
                  child: Text(
                    // Without a city nobody knows when the day begins.
                    hijri == null ? l10n.calendar : format.hijri(hijri),
                    style: titleStyle(theme.textTheme.titleMedium)
                        ?.copyWith(fontSize: 16),
                  ),
                ),
                Icon(
                  Icons.calendar_month_outlined,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
