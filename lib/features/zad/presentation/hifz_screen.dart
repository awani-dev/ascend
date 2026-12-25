import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/presentation/hifz_add_sheet.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/hifz_settings.dart';
import 'package:ascend/features/zad/presentation/hifz_surah_sheet.dart';
import 'package:ascend/features/zad/presentation/narration.dart';
import 'package:ascend/features/zad/presentation/pause_tile.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What is due today, and every surah that is being memorized.
class HifzScreen extends ConsumerWidget {
  const new({super.key});

  Future<void> _openSettings(BuildContext context) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: HifzSettings(),
          ),
        ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final surahs = ref.watch(surahsProvider);
    final hifz = ref.watch(hifzProvider);
    final isReady = surahs.hasValue && hifz.hasValue;
    final isNew = isReady && hifz.requireValue.byRef.isEmpty;
    return ScrollPage(
      title: l10n.memorize,
      actions: [
        if (isReady && !isNew)
          IconButton(
            tooltip: l10n.navSettings,
            onPressed: () => unawaited(_openSettings(context)),
            icon: const Icon(Icons.tune_outlined),
          ),
      ],
      slivers: [
        if (!isReady)
          SliverFillRemaining(
            child: Unread(
              hasFailed: surahs.hasError || hifz.hasError,
              onRetry: () => ref
                ..invalidate(surahsProvider)
                ..invalidate(hifzProvider),
            ),
          )
        else
          pageList(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: isNew
                ? const [_Welcome()]
                : [
                    const _Today(),
                    const SizedBox(height: 16),
                    for (final number in hifz.requireValue.bySurah.keys)
                      if (number <= surahs.requireValue.length)
                        _SurahRow(
                          surahs: surahs.requireValue,
                          number: number,
                          hifz: hifz.requireValue,
                        ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => unawaited(showAddVerses(context)),
                      icon: const Icon(Icons.add_outlined),
                      label: Text(l10n.addVerses),
                    ),
                    const SizedBox(height: 20),
                    HintText(l10n.memorizeTeacher),
                  ],
          ),
      ],
    );
  }
}

/// Before anything is memorized.
class _Welcome extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Narration(
              text: l10n.hadithAscend,
              source: l10n.hadithAscendSource,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(l10n.memorizeIntro, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 12),
        HintText(l10n.memorizeTeacher),
        const SizedBox(height: 24),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
          onPressed: () => unawaited(showAddVerses(context)),
          child: Text(l10n.memorizeChoose),
        ),
      ],
    );
  }
}

class _Today extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final loaded = ref.watch(hifzDayProvider);
    if (loaded.value == null) {
      return Unread.row(
        hasFailed: loaded.hasError,
        onRetry: () => ref.invalidate(letterCountsProvider),
      );
    }
    if (ref.watch(pauseProvider) != null) return const PausedCard();
    final HifzDay(:day, :today, :tomorrow, :answered) = loaded.requireValue;
    final isBack =
        answered == 0 &&
        (ref.watch(zadDaysProvider).value?.isBack(day) ?? false);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: today.isDone
              ? [
                  Text(
                    answered > 0 ? l10n.doneForToday : l10n.nothingDue,
                    style: theme.textTheme.titleMedium,
                  ),
                  if (tomorrow.review.isNotEmpty)
                    Text(
                      format.digits(l10n.dueTomorrow(tomorrow.review.length)),
                      style: quiet,
                    ),
                ]
              : [
                  if (isBack) ...[
                    Text(
                      format.digits(
                        l10n.welcomeBack(
                          today.review.length + today.learn.length,
                        ),
                      ),
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                  ],
                  for (final task in [
                    if (today.review.isNotEmpty)
                      l10n.reviewVerses(today.review.length),
                    if (today.learn.isNotEmpty)
                      l10n.learnVerses(today.learn.length),
                  ])
                    Text(
                      format.digits(task),
                      style: theme.textTheme.titleMedium,
                    ),
                  Text(format.aboutMinutes(today.time), style: quiet),
                  const SizedBox(height: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                    onPressed: () => unawaited(context.push('/zad/session')),
                    child: Text(l10n.start),
                  ),
                ],
        ),
      ),
    );
  }
}

class _SurahRow extends ConsumerWidget {
  const new({required this.surahs, required this.number, required this.hifz});

  final List<Surah> surahs;
  final int number;
  final Hifz hifz;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final surah = surahs[number - 1];
    final ladder = ref.watch(settingsProvider.select((s) => s.zad)).ladder;
    final memory = hifz.memoryOf(surah, ladder, ref.watch(zadDayProvider));
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.fromSTEB(8, 4, 8, 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      leading: StarBadge(
        format.digits(number),
        filled: memory == SurahMemory.firm,
      ),
      title: Text(surah.name(context)),
      subtitle: Text(
        [
          memory.nameIn(context),
          format.digits(
            l10n.ofVerses('${hifz.learnedIn(surah)}', '${surah.ayahCount}'),
          ),
        ].join(' · '),
      ),
      trailing: const Icon(Icons.chevron_right_outlined),
      onTap: () => unawaited(showHifzSurah(context, surahs, number)),
    );
  }
}
