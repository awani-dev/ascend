import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/controls/words_switches.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/font_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final _sample = tasbeehList.firstWhere((t) => t.id == 'twoWords');

/// What stands under the Arabic of the athkar, their size and font, with a
/// sample that follows them.
class AthkarTextSettings extends ConsumerWidget {
  const new({this.place, this.offered = Words.values, super.key});

  /// Where it is opened. Null on a page that sets each place elsewhere.
  final TextPlace? place;

  /// What the texts there have under the Arabic.
  final Iterable<Words> offered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final said = _sample.steps.single;
    final format = ref.formatter(context);
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    void set(AppearanceSettings value) =>
        ref.change((s) => s.copyWith(appearance: value));
    final belowSize = appearance.belowSize / 100;
    final below = theme.textTheme.bodyLarge?.apply(fontSizeFactor: belowSize);
    bool shows(Words words) =>
        offered.contains(words) &&
        (place == null ? TextPlace.ofAthkar : [place!]).any(
          (place) => ref.shows(context, words, place),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (place case final place?) WordsChips(place, offered: offered),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                Text(
                  said.arabic,
                  key: const ValueKey('athkar-sample'),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  // The same style as the reading page.
                  style: ref.arabicStyle(
                    said.arabic,
                    appearance.athkarFontSize,
                    height: 1.95,
                    color: colors.onSurface,
                  ),
                ),
                for (final (text, style) in [
                  if (shows(Words.transliteration))
                    (said.latin, below?.apply(color: colors.primary)),
                  if (shows(Words.translation)) (said.meaning.en, below),
                  if (shows(Words.reward))
                    (
                      _sample.virtue.of(context.languageCode),
                      theme.textTheme.bodyMedium?.apply(
                        color: colors.onSurfaceVariant,
                        fontSizeFactor: belowSize,
                      ),
                    ),
                ])
                  Text(text, textAlign: TextAlign.center, style: style),
              ],
            ),
          ),
        ),
        SliderTile(
          label: l10n.textSize,
          value: appearance.athkarFontSize,
          format: (v) => format.digits(v.round()),
          min: AppearanceSettings.minAthkarFont,
          max: AppearanceSettings.maxAthkarFont,
          defaultValue: AppearanceSettings.defaultAthkarFont,
          onChanged: (v) => set(appearance.copyWith(athkarFontSize: v)),
        ),
        if (Words.values.any(shows))
          BelowSizeTile(
            value: appearance.belowSize,
            onChanged: (v) => set(appearance.copyWith(belowSize: v)),
          ),
        FontTile<ArabicFont>(
          label: l10n.arabicFont,
          value: appearance.arabicFont,
          fonts: ArabicFont.values,
          sample: said.arabic,
          onChanged: (v) => set(appearance.copyWith(arabicFont: v)),
        ),
      ],
    );
  }
}
