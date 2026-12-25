import 'dart:async';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/zad/presentation/challenge_card.dart';
import 'package:ascend/features/zad/presentation/challenge_providers.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/pause_tile.dart';
import 'package:ascend/features/zad/presentation/star_map.dart';
import 'package:ascend/features/zad/presentation/today_card.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:ascend/features/zad/presentation/zad_settings_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Everything that was gathered so far: the surahs known, the verses read and
/// the days on which something was done.
class ZadScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _openSettings(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: ZadSettingsView(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final surahs = ref.watch(surahsProvider);
    final hifz = ref.watch(hifzProvider);
    final read = ref.watch(versesReadProvider);
    final days = ref.watch(zadDaysProvider);
    final all = [surahs, hifz, read, days];
    return ScrollPage(
      title: l10n.zad,
      returnsToTop: true,
      actions: [
        IconButton(
          tooltip: l10n.navSettings,
          onPressed: () => unawaited(_openSettings(context)),
          icon: const Icon(Icons.tune_outlined),
        ),
      ],
      slivers: [
        if (!all.every((loaded) => loaded.hasValue))
          SliverFillRemaining(
            child: Unread(
              hasFailed: all.any((loaded) => loaded.hasError),
              onRetry: () => ref
                ..invalidate(surahsProvider)
                ..invalidate(hifzProvider)
                ..invalidate(versesReadProvider)
                ..invalidate(zadDaysProvider),
            ),
          )
        else ...[
          pageList(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            children: [
              HintText(l10n.zadLine),
              if (ref.watch(pauseProvider) != null) ...[
                const SizedBox(height: 16),
                const PausedCard(),
              ],
              const SizedBox(height: 20),
              _Heading(format.digits(l10n.yourSurahs)),
              const SizedBox(height: 12),
              const StarLegend(),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: StarMap(
              surahs: surahs.requireValue,
              hifz: hifz.requireValue,
            ),
          ),
          pageList(
            // Leaves room for the arrow back to the top.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              HintText(l10n.hifzFirmMeaning),
              const SizedBox(height: 24),
              const ChallengeCard(),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      for (final (count, label) in [
                        (read.requireValue, l10n.versesReadLabel),
                        (hifz.requireValue.learnedCount, l10n.versesKnownLabel),
                      ])
                        Expanded(
                          child: _Number(
                            number: format.digits(count),
                            label: label(count),
                          ),
                        ),
                      Expanded(
                        child: Semantics(
                          button: true,
                          child: InkWell(
                            onTap: () =>
                                unawaited(context.push('/zad/milestones')),
                            child: _Number(
                              number: format.digits(
                                ref.watch(milestonesProvider).value?.length ??
                                    0,
                              ),
                              label: l10n.milestones,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _Weeks(),
              const SizedBox(height: 24),
              HintText(format.digits(l10n.zadMeaning)),
            ],
          ),
        ],
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const new(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Number extends StatelessWidget {
  const new({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              number,
              style: displayFont(theme.textTheme.headlineMedium),
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// The days with something done, a week in each row. Today is the last one.
class _Weeks extends ConsumerWidget {
  const new();

  static const _count = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final today = ref.watch(zadDayProvider);
    final days = ref.watch(zadDaysProvider).requireValue;
    final weekday = DateFormat.E(context.languageCode);
    bool isDone(int ago) => days.on(today.addDays(-ago)).isNotEmpty;
    final done = [
      for (var ago = 0; ago < _count * 7; ago++)
        if (isDone(ago)) ago,
    ].length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(format.digits(l10n.lastFiveWeeks)),
        const SizedBox(height: 4),
        const DaysInARow(),
        const SizedBox(height: 12),
        Semantics(
          container: true,
          label: format.digits(l10n.days(done)),
          excludeSemantics: true,
          child: Column(
            spacing: 6,
            children: [
              Row(
                children: [
                  for (var ago = 6; ago >= 0; ago--)
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          weekday.format(today.addDays(-ago).asUtcMidnight),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              for (var week = _count - 1; week >= 0; week--)
                Row(
                  children: [
                    for (var day = 6; day >= 0; day--)
                      Expanded(
                        child: _Day(
                          isDone: isDone(week * 7 + day),
                          isToday: week == 0 && day == 0,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        HintText(l10n.restDayHint),
      ],
    );
  }
}

class _Day extends StatelessWidget {
  const new({required this.isDone, required this.isToday});

  final bool isDone;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isDone ? colors.primary : colors.surfaceContainerHighest,
          border: isToday ? Border.all(color: colors.primary, width: 2) : null,
        ),
        child: isDone
            ? Icon(Icons.check_outlined, size: 18, color: colors.onPrimary)
            : null,
      ),
    );
  }
}
