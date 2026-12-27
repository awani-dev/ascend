import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/controls/words_switches.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/font_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final _sample = tasbeehList.firstWhere((t) => t.id == 'twoWords').steps[0];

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
    final format = ref.formatter(context);
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    void set(AppearanceSettings value) =>
        ref.change((s) => s.copyWith(appearance: value));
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
                  _sample.arabic,
                  key: const ValueKey('athkar-sample'),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  // The same style as the reading page.
                  style: ref.arabicStyle(
                    _sample.arabic,
                    appearance.athkarFontSize,
                    height: 1.95,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                for (final (text, color) in [
                  if (shows(Words.transliteration))
                    (_sample.latin, theme.colorScheme.primary),
                  if (shows(Words.translation))
                    (_sample.meaning.en, theme.colorScheme.onSurface),
                ])
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodyLarge?.apply(
                      color: color,
                      fontSizeFactor: appearance.belowSize / 100,
                    ),
                  ),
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
          sample: _sample.arabic,
          onChanged: (v) => set(appearance.copyWith(arabicFont: v)),
        ),
      ],
    );
  }
}
