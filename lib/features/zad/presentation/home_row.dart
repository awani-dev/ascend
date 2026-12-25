import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/today_line.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What there is to review or to learn today, in one quiet row. It is not
/// there when nothing is left, during a pause, or when nothing is memorized.
class HifzHomeRow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => EaseSize(
    alignment: Alignment.topCenter,
    child: switch (_due(ref)) {
      final due? => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: _Row(due),
      ),
      null => const SizedBox(width: double.infinity),
    },
  );

  static HifzDue? _due(WidgetRef ref) {
    final isWanted = ref.watch(
      settingsProvider.select((s) => s.zad.isShown && s.zad.isOnHome),
    );
    // Nothing more is read for someone who does not memorize.
    if (!isWanted ||
        (ref.watch(hifzProvider).value?.byRef.isEmpty ?? true) ||
        !ref.watch(zadDaysProvider).hasValue ||
        ref.watch(pauseProvider) != null) {
      return null;
    }
    final plan = ref.watch(hifzDayProvider).value?.today;
    final surahs = ref.watch(surahsProvider).value;
    return plan == null || surahs == null || surahs.isEmpty
        ? null
        : HifzDue.of(plan, surahs);
  }
}

class _Row extends ConsumerWidget {
  const new(this.due);
  final HifzDue due;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final title = switch (format.places(due)) {
      final place? when due.isReview => l10n.reviewPlace(place),
      final place? => l10n.learnPlace(place),
      null when due.isReview => format.digits(l10n.reviewVerses(due.count)),
      null => format.digits(l10n.learnVerses(due.count)),
    };
    final anchor = ref.watch(settingsProvider.select((s) => s.zad.reminder));
    final moment = switch (anchor) {
      ClockAnchor(:final minute) => format.minuteOfDay(minute),
      final anchor? => l10n.afterPrayerName(format.anchor(anchor)),
      null => l10n.whenItSuits,
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => unawaited(context.push('/zad/session')),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            spacing: 16,
            children: [
              Icon(
                Icons.school_outlined,
                size: 26,
                color: colors.onSurfaceVariant,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(title, style: theme.textTheme.titleMedium),
                    Text(
                      moment,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    if (ref.watch(todayStepsProvider) case final steps?) ...[
                      const SizedBox(height: 8),
                      TodayLine(steps),
                    ],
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
    );
  }
}
