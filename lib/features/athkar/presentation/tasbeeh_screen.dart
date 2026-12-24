import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every counter, with its source and today's count.
class TasbeehScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(tasbeehProvider).value;
    return ScrollPage(
      title: context.l10n.tasbeeh,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          sliver: SliverList.separated(
            itemCount: tasbeehList.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, index) => _TasbeehCard(
              item: tasbeehList[index],
              count: counts?.of(tasbeehList[index]) ?? 0,
            ),
          ),
        ),
      ],
    );
  }
}

class _TasbeehCard extends ConsumerWidget {
  const new({required this.item, required this.count});
  final Tasbeeh item;
  final int count;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final heading = tasbeehHeading(context, item);
    final times = [
      for (final step in item.steps)
        if (step.times case final times?) format.digits('$times×'),
    ].join(' · ');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => unawaited(context.push('/tasbeeh/${item.id}')),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (heading != null)
                Text(
                  heading,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              Text(
                item.steps.map((s) => s.arabic).join(arabicSeparator),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.rtl,
                style: ref.arabicStyle(
                  item.steps.first.arabic,
                  22,
                  height: 1.8,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        if (times.isNotEmpty) times,
                        format.digits(item.source.of(context.languageCode)),
                      ].join('\n'),
                      style: muted,
                    ),
                  ),
                  if (count > 0) ...[
                    const SizedBox(width: 12),
                    ValuePill(format.digits(count)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
