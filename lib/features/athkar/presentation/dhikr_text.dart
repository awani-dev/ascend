import 'dart:async';

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The words of one dhikr, what they mean and where they are from.
class DhikrText extends ConsumerWidget {
  const new({required this.dhikr, super.key});
  final Dhikr dhikr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isArabic = context.languageCode == 'ar';
    final size = ref.watch(
      settingsProvider.select((s) => s.appearance.athkarFontSize),
    );
    final virtue = isArabic ? dhikr.virtue : dhikr.virtueEnglish;
    final source = isArabic
        ? dhikr.source
        : dhikr.sourceEnglish ?? dhikr.source;
    return BackToTop(
      after: 200,
      child: ListView(
        // Below the text there is room for the arrow.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 72),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Text(
                dhikr.arabic,
                textDirection: TextDirection.rtl,
                style: ref.arabicStyle(
                  dhikr.arabic,
                  size,
                  height: 1.95,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          if (!isArabic && dhikr.translation != null) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                dhikr.translation!,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
          if (virtue != null && virtue.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              color: theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outlined,
                      size: 20,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        virtue,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  source,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.share,
                // The text as published, with its source.
                onPressed: () => unawaited(
                  shareText(
                    [
                      dhikr.arabic,
                      if (!isArabic) ?dhikr.translation,
                      source,
                    ].join('\n\n'),
                  ),
                ),
                icon: const Icon(Icons.share_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
