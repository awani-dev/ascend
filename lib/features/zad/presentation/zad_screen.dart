import 'dart:async';

import 'package:ascend/core/badges.dart';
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
import 'package:ascend/features/zad/presentation/star_map.dart';
import 'package:ascend/features/zad/presentation/today_card.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:ascend/features/zad/presentation/zad_settings_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// What there is to do today, and everything that was gathered so far: the
/// verses read, the days on which something was done and the surahs known.
class ZadScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ZadScreen> createState() => _ZadScreenState();
}

class _ZadScreenState extends ConsumerState<ZadScreen> {
  /// Whether the surahs are a list. Null until the user has chosen.
  bool? _showsNames;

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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    // Large text has more room beside a star than in it.
    final showsNames =
        _showsNames ?? MediaQuery.textScalerOf(context).scale(10) > 13;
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
              const SizedBox(height: 16),
              TodayCard(surahs: surahs.requireValue, opensZad: false),
              const SizedBox(height: 12),
              const ChallengeCard(),
              const SizedBox(height: 12),
              _Gathered(
                read: read.requireValue,
                known: hifz.requireValue.learnedCount,
              ),
              const SizedBox(height: 24),
              const _Weeks(),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: SectionHeading(format.digits(l10n.yourSurahs)),
                  ),
                  IconButton(
                    tooltip: showsNames ? l10n.showStars : l10n.showNames,
                    onPressed: () => setState(() => _showsNames = !showsNames),
                    icon: Icon(
                      showsNames
                          ? Icons.apps_outlined
                          : Icons.format_list_bulleted_outlined,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const StarLegend(),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: StarMap(
              surahs: surahs.requireValue,
              hifz: hifz.requireValue,
              showsNames: showsNames,
            ),
          ),
          pageList(
            // Leaves room for the arrow back to the top.
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              HintText(l10n.hifzFirmMeaning),
              const SizedBox(height: 16),
              HintText(format.digits(l10n.zadMeaning)),
            ],
          ),
        ],
      ],
    );
  }
}

/// The verses read and known, and the way to the milestones.
class _Gathered extends ConsumerWidget {
  const new({required this.read, required this.known});

  final int read;
  final int known;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final milestones = ref.watch(milestonesProvider).value?.length ?? 0;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [
                for (final (count, label) in [
                  (read, l10n.versesReadLabel),
                  (known, l10n.versesKnownLabel),
                ])
                  Expanded(
                    child: _Number(
                      number: format.digits(count),
                      label: label(count),
                    ),
                  ),
              ],
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsetsDirectional.only(
              start: 20,
              end: 12,
            ),
            title: Text(l10n.milestones),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                ValuePill(format.digits(milestones)),
                const Icon(Icons.chevron_right_outlined),
              ],
            ),
            onTap: () => unawaited(context.push('/zad/milestones')),
          ),
        ],
      ),
    );
  }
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
              style: titleStyle(theme.textTheme.headlineMedium),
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
        SectionHeading(format.digits(l10n.lastFiveWeeks)),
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
                        child: _DayMark(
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

class _DayMark extends StatelessWidget {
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
