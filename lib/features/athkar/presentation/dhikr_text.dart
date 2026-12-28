import 'dart:async';

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/sharing/presentation/image_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

extension DhikrWords on WidgetRef {
  /// What there is to show of [dhikr], with the numerals of the settings.
  ImageText wordsOf(BuildContext context, Dhikr dhikr) {
    final digits = formatter(context).digits;
    final reward = dhikr.virtueIsNote
        ? null
        : dhikr.virtueIn(context.languageCode);
    return (
      arabic: digits(dhikr.arabic),
      latin: dhikr.transliteration,
      words: dhikr.translation == null ? null : digits(dhikr.translation!),
      // The books are quoted with the numerals of their own edition.
      source: digits(
        context.languageCode == 'ar'
            ? dhikr.source
            : dhikr.sourceEnglish ?? dhikr.source,
      ),
      wordsSource: null,
      reward: reward == null ? null : digits(reward),
      reference: dhikr.reference,
    );
  }
}

/// The words of one dhikr, what they mean and where they are from.
class DhikrText extends ConsumerWidget {
  const new({required this.dhikr, super.key});
  final Dhikr dhikr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final size = ref.watch(
      settingsProvider.select((s) => s.appearance.athkarFontSize),
    );
    final belowSize =
        ref.watch(settingsProvider.select((s) => s.appearance.belowSize)) / 100;
    final said = ref.wordsOf(context, dhikr);
    final virtue = dhikr.virtueIn(context.languageCode);
    bool shows(Words words) => ref.shows(context, words, TextPlace.athkar);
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
                said.arabic!,
                textDirection: TextDirection.rtl,
                style: ref.arabicStyle(
                  said.arabic!,
                  size,
                  height: 1.95,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          for (final (text, color) in [
            if (shows(Words.transliteration))
              (said.latin, theme.colorScheme.primary),
            if (shows(Words.translation))
              (said.words, theme.colorScheme.onSurface),
          ])
            if (text != null) ...[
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
          if (virtue != null && shows(Words.reward)) ...[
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
                        ref.formatter(context).digits(virtue),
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: switch (dhikr) {
              Dhikr(:final reference?) => HadithSource(
                source: said.source,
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
                    label: Text(said.source),
                  ),
                ],
              ),
              _ => Text(said.source),
            },
          ),
        ],
      ),
    );
  }
}
