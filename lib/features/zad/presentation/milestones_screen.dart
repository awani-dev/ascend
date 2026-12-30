import 'dart:async';

import 'package:ascend/core/hues.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/zad/domain/milestone.dart';
import 'package:ascend/features/zad/presentation/challenge_providers.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// What has happened, each with its day. No titles and no ranks.
class MilestonesScreen extends ConsumerWidget {
  const new({super.key});

  static String _name(AppLocalizations l10n, Milestone milestone) =>
      switch (milestone.kind) {
        MilestoneKind.surahs => l10n.milestoneSurahs(milestone.count),
        MilestoneKind.juzAmma => l10n.milestoneJuzAmma,
        MilestoneKind.juz when milestone.count == 30 =>
          l10n.milestoneWholeQuran,
        MilestoneKind.juz => l10n.milestoneJuz(milestone.count),
        MilestoneKind.reading => l10n.milestoneReading(milestone.count),
        MilestoneKind.days => l10n.daysInARow(milestone.count),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final date = DateFormat.yMMMd(context.languageCode);
    final milestones = ref.watch(milestonesProvider);
    return ScrollPage(
      title: l10n.milestones,
      returnsToTop: true,
      slivers: [
        if (!milestones.hasValue)
          SliverFillRemaining(
            child: Unread(
              hasFailed: milestones.hasError,
              onRetry: () => ref.invalidate(milestonesProvider),
            ),
          )
        else if (milestones.requireValue.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyState(
              icon: Icons.flag_outlined,
              hue: Hue.orange,
              text: l10n.noMilestones,
              action: FilledButton(
                onPressed: () => unawaited(context.push('/zad/hifz')),
                child: Text(l10n.memorize),
              ),
            ),
          )
        else
          pageList(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
            children: [
              for (final (milestone, day) in milestones.requireValue)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(format.digits(_name(l10n, milestone))),
                  subtitle: Text(
                    [
                      format.digits(date.format(day.asUtcMidnight)),
                      if (milestone.kind == MilestoneKind.juz &&
                          milestone.count == 30)
                        l10n.milestoneTeacher,
                    ].join('\n'),
                  ),
                  trailing: IconButton(
                    tooltip: MaterialLocalizations.of(context).shareButtonLabel,
                    onPressed: () => unawaited(
                      shareText(
                        '${format.digits(_name(l10n, milestone))} · Ascend',
                      ),
                    ),
                    icon: const Icon(Icons.share_outlined),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
