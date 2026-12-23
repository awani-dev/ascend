import 'dart:async';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/athkar/presentation/count_button.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The last used dhikr on the home page, with how far it is. Opens the counter.
class TasbeehCard extends ConsumerWidget {
  const new({this.isTile = false, super.key});

  /// Half as wide, for a place beside another card.
  final bool isTile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(tasbeehProvider).value;
    if (counts == null) return const SizedBox(height: 96);
    final item = counts.current;
    final step = counts.progress(item).step;
    final fills = counts.fills(item);
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => unawaited(context.push('/tasbeeh/${item.id}')),
        child: Padding(
          padding: isTile
              ? const EdgeInsets.fromLTRB(14, 10, 14, 12)
              : const EdgeInsetsDirectional.fromSTEB(20, 12, 14, 14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step.arabic,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: TextDirection.rtl,
                          style: ref.arabicStyle(
                            step.arabic,
                            20,
                            height: 1.6,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        Wrap(
                          spacing: 10,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n.tasbeeh,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            Text(
                              format.digits(
                                l10n.todayCount('${counts.of(item)}'),
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontFeatures: tabularFigures,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!isTile) ...[
                    const SizedBox(width: 12),
                    const Icon(Icons.chevron_right_outlined),
                  ],
                ],
              ),
              if (fills.isNotEmpty)
                Padding(
                  padding: EdgeInsetsDirectional.only(
                    top: isTile ? 6 : 10,
                    end: isTile ? 0 : 6,
                  ),
                  child: CountBar(fills),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
