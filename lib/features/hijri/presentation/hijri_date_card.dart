import 'dart:async';

import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/moon/presentation/moon_providers.dart';
import 'package:ascend/features/prayer_times/presentation/moon_disc.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Today's Hijri date with tonight's moon. Opens the calendar, whose first card
/// leads on to the moon.
class HijriDateCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final colors = Theme.of(context).colorScheme;
    final hijri = ref.watch(hijriTodayProvider);
    final moon = ref.watch(moonOfDayProvider(ref.watch(todayProvider)));
    return HomeRow(
      tooltip: l10n.calendar,
      icon: Semantics(
        label:
            '${format.moonPhase(moon.phase)}, '
            '${format.percent(moon.light.lit)}',
        child: MoonDisc(
          cycle: moon.light.cycle,
          size: 28,
          isSouthern: ref.watch(isSouthernProvider),
          shade: Sky.night.horizon,
        ),
      ),
      // Without a city nobody knows when the day begins.
      title: Text(hijri == null ? l10n.calendar : format.hijri(hijri)),
      trailing: Icon(
        Icons.chevron_right_outlined,
        color: colors.onSurfaceVariant,
      ),
      onTap: () => unawaited(context.push('/calendar')),
    );
  }
}
