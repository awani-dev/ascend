import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Leads from the Quran page to what is being memorized, and says what is due.
class HifzCard extends ConsumerWidget {
  const new({required this.surahs, super.key});
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hifz = ref.watch(hifzProvider).value;
    final day = ref.watch(hifzDayProvider).value;
    if (hifz == null || day == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    // The surah that comes next, or the one that was added last.
    final at =
        [...day.today.review, ...day.today.learn].firstOrNull ??
        hifz.lastAdded?.ref;
    final surah = at == null ? null : surahs[at.surah - 1];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => unawaited(context.push('/zad/hifz')),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 14, 12, 14),
            child: Row(
              spacing: 20,
              children: [
                const IconBadge(Icons.school_outlined),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(l10n.memorize, style: theme.textTheme.titleMedium),
                      Text(
                        surah == null
                            ? l10n.memorizeNone
                            : [
                                surah.name(context),
                                format.digits(
                                  l10n.ofVerses(
                                    '${hifz.learnedIn(surah)}',
                                    '${surah.ayahCount}',
                                  ),
                                ),
                              ].join(' · '),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      if (!day.today.isDone)
                        Text(
                          format.digits(
                            hifzTasks(context, day.today).join(' · '),
                          ),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.primary,
                          ),
                        ),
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
      ),
    );
  }
}
