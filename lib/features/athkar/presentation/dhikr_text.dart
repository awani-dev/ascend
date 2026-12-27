import 'dart:async';

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/sharing/presentation/image_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
    final belowSize =
        ref.watch(settingsProvider.select((s) => s.appearance.belowSize)) / 100;
    // The books are quoted with the numerals of their own edition.
    final digits = ref.formatter(context).digits;
    final words = digits(dhikr.arabic);
    final virtue = digits(dhikr.virtueIn(context.languageCode) ?? '');
    final source = digits(
      isArabic ? dhikr.source : dhikr.sourceEnglish ?? dhikr.source,
    );
    final translation = dhikr.translation == null
        ? null
        : digits(dhikr.translation!);
    bool shows(Words words) => ref.shows(context, words, TextPlace.athkar);
    final below = [
      if (shows(Words.transliteration))
        if (dhikr.transliteration case final latin?)
          (latin, theme.colorScheme.primary),
      if (shows(Words.translation))
        if (translation != null) (translation, theme.colorScheme.onSurface),
    ];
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
                words,
                textDirection: TextDirection.rtl,
                style: ref.arabicStyle(
                  words,
                  size,
                  height: 1.95,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          for (final (text, color) in below) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                text,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyLarge?.apply(
                  color: color,
                  fontSizeFactor: belowSize,
                ),
              ),
            ),
          ],
          if (virtue.isNotEmpty && shows(Words.reward)) ...[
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
                        style: theme.textTheme.bodyMedium?.apply(
                          color: theme.colorScheme.onSecondaryContainer,
                          fontSizeFactor: belowSize,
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
                child: switch (dhikr) {
                  Dhikr(:final reference?) => HadithSource(
                    source: source,
                    reference: reference,
                  ),
                  Dhikr(:final verse?) => Wrap(
                    crossAxisAlignment: .center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      ValuePill(
                        context.l10n.navQuran,
                        icon: Icons.verified_outlined,
                      ),
                      TextButton.icon(
                        onPressed: () => unawaited(
                          context.push('/read/${verse.surah}/${verse.ayah}'),
                        ),
                        icon: const Icon(Icons.menu_book_outlined, size: 18),
                        label: Text(source),
                      ),
                    ],
                  ),
                  _ => Text(source),
                },
              ),
              IconButton(
                tooltip: context.l10n.share,
                // The text as published, with its source.
                onPressed: () => unawaited(
                  shareText(
                    [
                      words,
                      for (final (text, _) in below) text,
                      source,
                    ].join('\n\n'),
                  ),
                ),
                icon: const Icon(Icons.share_outlined),
              ),
              ImageButton(place: TextPlace.athkar, (
                arabic: words,
                latin: dhikr.transliteration,
                words: translation,
                source: source,
                wordsSource: null,
                reward: virtue.isEmpty || dhikr.virtueIsNote ? null : virtue,
                reference: dhikr.reference,
              )),
            ],
          ),
        ],
      ),
    );
  }
}
