import 'dart:math';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/zad/domain/covered_words.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/narration.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A clear end: what was done, and when it goes on.
class HifzSessionEnd extends ConsumerWidget {
  const new({
    required this.surahs,
    required this.reviewed,
    required this.learned,
    required this.firm,
    required this.onClose,
    super.key,
  });

  final List<Surah> surahs;
  final int reviewed;
  final int learned;

  /// Surahs that became firm in this session.
  final Set<int> firm;
  final VoidCallback onClose;

  /// What comes next and in how many days, if there is anything.
  static (AyahRange, int)? _next(WidgetRef ref) {
    final day = ref.watch(hifzDayProvider).value;
    final hifz = ref.watch(hifzProvider).value;
    if (day == null || hifz == null) return null;
    final HifzDay(:tomorrow, day: today) = day;
    if (!tomorrow.isDone) {
      final verses = tomorrow.review.isEmpty ? tomorrow.learn : tomorrow.review;
      return (rangesOf(verses).first, 1);
    }
    final ladder = ref.watch(settingsProvider.select((s) => s.zad)).ladder;
    final byDays = <int, List<AyahRef>>{};
    for (final ayah in hifz.byRef.values) {
      if (ayah.memory case final memory?) {
        final days = max(1, ladder.dueOf(memory).differenceInDays(today));
        (byDays[days] ??= []).add(ayah.ref);
      }
    }
    if (byDays.isEmpty) return null;
    final days = byDays.keys.reduce(min);
    return (rangesOf(byDays[days]!).first, days);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final quiet = theme.textTheme.bodyLarge?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final hasDone = reviewed + learned > 0;
    final next = _next(ref);
    final isEvenDay = ref.watch(zadDayProvider).asUtcMidnight.day.isEven;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Star(),
            const SizedBox(height: 24),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.doneForToday,
                textAlign: TextAlign.center,
                style: titleStyle(theme.textTheme.headlineMedium),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasDone
                  ? format.digits(
                      [
                        if (reviewed > 0) l10n.versesReviewed(reviewed),
                        if (learned > 0) l10n.versesLearned(learned),
                      ].join(' · '),
                    )
                  : l10n.nothingDue,
              textAlign: TextAlign.center,
              style: quiet,
            ),
            for (final surah in firm) ...[
              const SizedBox(height: 16),
              _FirmSurah(surahs[surah - 1]),
            ],
            if (next case (final range, final days)) ...[
              const SizedBox(height: 16),
              Text(
                format.digits(switch (rangeName(format, surahs, range)) {
                  final place when days == 1 => l10n.nextTomorrow(place),
                  final place => l10n.nextDue(place, days),
                }),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
            const SizedBox(height: 28),
            Narration(
              text: isEvenDay ? l10n.hadithConstant : l10n.hadithKeepGoing,
              source: isEvenDay
                  ? l10n.hadithConstantSource
                  : l10n.hadithKeepGoingSource,
              reference: isEvenDay
                  ? const HadithReference.bukhari(6464)
                  : const HadithReference.bukhari(5033),
            ),
            const SizedBox(height: 28),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
              onPressed: onClose,
              child: Text(l10n.close),
            ),
          ],
        ),
      ),
    );
  }
}

/// The star that grows when the work is done.
class _Star extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.of(context, Motion.long * 2),
        curve: Curves.easeOutBack,
        builder: (_, value, child) =>
            Transform.scale(scale: value, child: child),
        child: const StarBadge.icon(
          Icons.check_outlined,
          size: 112,
          filled: true,
        ),
      ),
    ),
  );
}

/// A surah that became firm.
class _FirmSurah extends ConsumerWidget {
  const new(this.surah);
  final Surah surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 12,
    children: [
      ExcludeSemantics(
        child: StarBadge(
          ref.formatter(context).digits(surah.number),
          filled: true,
        ),
      ),
      Flexible(
        child: Text(
          context.l10n.surahFirm(surah.name(context)),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    ],
  );
}
