import 'dart:async';

import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Whether home has the way to memorizing.
final hasMemorizeTileProvider = Provider.autoDispose<bool>(
  (ref) => ref.watch(
    settingsProvider.select((s) => s.zad.isShown && s.zad.isOnHome),
  ),
);

/// The way to memorizing, with what there is to review or to learn today.
class MemorizeTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    // Nothing more is read for someone who does not memorize.
    final verses = ref.watch(hifzProvider).value?.byRef;
    final hasVerses = verses != null && verses.isNotEmpty;
    final isPaused = hasVerses && ref.watch(pauseProvider) != null;
    final isActive =
        hasVerses && ref.watch(zadDaysProvider).hasValue && !isPaused;
    final plan = isActive ? ref.watch(hifzDayProvider).value?.today : null;
    final surahs = isActive ? ref.watch(surahsProvider).value : null;
    final isKnown = plan != null && surahs != null && surahs.isNotEmpty;
    final due = isKnown ? HifzDue.of(plan, surahs) : null;
    return HomeTile(
      icon: const Icon(Icons.school_outlined),
      title: l10n.memorize,
      detail: due != null
          ? format.places(due) ??
                format.digits(
                  due.isReview
                      ? l10n.reviewVerses(due.count)
                      : l10n.learnVerses(due.count),
                )
          : isKnown
          ? l10n.doneToday
          : isPaused
          ? ''
          : verses == null || hasVerses
          ? null
          : l10n.start,
      onTap: () =>
          unawaited(context.push(due == null ? '/zad/hifz' : '/zad/session')),
    );
  }
}
