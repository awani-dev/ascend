import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/controls/words_switches.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/verse_meaning.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/font_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The start of the first surah's second verse, as published.
const _ayahSample = 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ';
const _englishSample = '[All] praise is [due] to Allāh, Lord of the worlds -';

/// The translation, font, size, layout and page colour, with a sample that
/// follows them.
class QuranTextSettings extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider);
    final quran = settings.quran;
    void set(QuranSettings value) =>
        ref.change((s) => s.copyWith(quran: value));
    final hasTranslation = ref.shows(
      context,
      Words.translation,
      TextPlace.quran,
    );
    final page = AscendTheme.page(theme, settings.appearance, quran.page);
    Widget choices<T extends Object>(
      String label,
      T value,
      Map<T, String> options,
      ValueChanged<T> onChanged,
    ) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final MapEntry(key: option, value: text) in options.entries)
                ChoiceChip(
                  label: Text(text),
                  selected: option == value,
                  onSelected: (_) => onChanged(option),
                ),
            ],
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const WordsChips(TextPlace.quran),
        if (hasTranslation && quran.layout == QuranLayout.flowing)
          HintText(l10n.translationByTap),
        ExcludeSemantics(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            decoration: BoxDecoration(
              color: page.colorScheme.surface,
              borderRadius: Corners.inner,
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                Text(
                  _ayahSample,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: ref.quranStyle(
                    quran.fontSize,
                    height: 2,
                    color: page.colorScheme.onSurface,
                  ),
                ),
                if (hasTranslation)
                  Text(
                    _englishSample,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: ref.translationStyle(
                      ref.meaningSize,
                      color: page.colorScheme.onSurface,
                    ),
                  ),
              ],
            ),
          ),
        ),
        SliderTile(
          label: l10n.textSize,
          value: quran.fontSize,
          format: (v) => format.digits(v.round()),
          min: QuranSettings.minFontSize,
          max: QuranSettings.maxFontSize,
          defaultValue: QuranSettings.defaultFontSize,
          onChanged: (v) => set(quran.copyWith(fontSize: v)),
        ),
        if (hasTranslation)
          BelowSizeTile(
            value: quran.belowSize,
            onChanged: (v) => set(quran.copyWith(belowSize: v)),
          ),
        FontTile<QuranFont>(
          label: l10n.font,
          value: quran.font,
          fonts: QuranFont.values,
          sample: _ayahSample,
          hint: l10n.quranFontHint,
          onChanged: (v) => set(quran.copyWith(font: v)),
        ),
        choices(l10n.readingLayout, quran.layout, {
          QuranLayout.ayah: l10n.layoutAyah,
          QuranLayout.flowing: l10n.layoutFlowing,
          QuranLayout.verses: l10n.layoutVerses,
        }, (v) => set(quran.copyWith(layout: v))),
        choices(l10n.pageColor, quran.page, {
          QuranPage.app: l10n.pageApp,
          QuranPage.sepia: l10n.pageSepia,
          QuranPage.night: l10n.pageNight,
        }, (v) => set(quran.copyWith(page: v))),
      ],
    );
  }
}
