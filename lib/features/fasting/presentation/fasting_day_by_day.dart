import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/hijri/presentation/month_grid.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class FastingDayByDay extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<FastingDayByDay> createState() => _FastingDayByDayState();
}

class _FastingDayByDayState extends ConsumerState<FastingDayByDay> {
  int _offset = 0;
  bool _forward = true;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    void show(int offset) => setState(() {
      _forward = offset > _offset;
      _offset = offset;
    });
    return Column(
      children: [
        MonthGrid(
          offset: _offset,
          forward: _forward,
          onShow: show,
          day: (date) {
            final hijri = ref.watch(hijriOfDayProvider(date));
            return _FastingDay(
              date: date,
              hijri: hijri,
              isToday: date == today,
              onTap: date.compareTo(today) < 0 || FastingPlan.isForbidden(hijri)
                  ? null
                  : () {
                      unawaited(HapticFeedback.selectionClick());
                      ref
                          .read(settingsProvider.notifier)
                          .changePlan(
                            (plan) => plan.toggled(date, hijri, today: today),
                          );
                    },
            );
          },
        ),
        // Under the month, so that nothing above it moves.
        EaseSize(
          alignment: Alignment.topCenter,
          child: _offset == 0
              ? const SizedBox(width: double.infinity)
              : Center(
                  child: TextButton.icon(
                    onPressed: () => show(0),
                    icon: const Icon(Icons.today_outlined),
                    label: Text(context.l10n.today),
                  ),
                ),
        ),
      ],
    );
  }
}

class _FastingDay extends ConsumerWidget {
  const new({
    required this.date,
    required this.hijri,
    required this.isToday,
    required this.onTap,
  });

  final CivilDate date;
  final HijriDate? hijri;
  final bool isToday;

  /// Null on days that have passed or are never fasted.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final isPlanned = ref.watch(plannedFastProvider(date));
    final color = onTap == null
        ? colors.onSurface.withValues(alpha: 0.38)
        : isPlanned
        ? colors.onPrimaryContainer
        : colors.onSurface;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: isPlanned,
      excludeSemantics: true,
      onTap: onTap,
      label: [
        format.fullDate(date),
        if (hijri case final hijri?) format.hijri(hijri),
        if (FastingPlan.isForbidden(hijri))
          context.l10n.noFastingDay
        else if (isPlanned)
          context.l10n.fasting,
      ].join(', '),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          animationDuration: Motion.of(context, Motion.short),
          color: isPlanned
              ? colors.primaryContainer.withValues(
                  alpha: onTap == null ? 0.38 : 1,
                )
              : colors.primaryContainer.withValues(alpha: 0),
          shape: RoundedRectangleBorder(
            borderRadius: Corners.badge,
            side: isToday
                ? BorderSide(color: colors.primary, width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    format.digits(date.day),
                    style: theme.textTheme.titleMedium?.copyWith(color: color),
                  ),
                  if (FastingPlan.isForbidden(hijri))
                    Icon(Icons.block_outlined, size: 16, color: color)
                  else if (hijri case final hijri?)
                    Text(
                      format.digits(hijri.day),
                      style: theme.textTheme.bodySmall?.copyWith(color: color),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
