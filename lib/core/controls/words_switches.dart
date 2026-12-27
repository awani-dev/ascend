import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

extension WordsNames on Words {
  String title(BuildContext context) => switch (this) {
    .translation => context.l10n.translation,
    .transliteration => context.l10n.transliteration,
    .reward => context.l10n.reward,
  };

  String hint(BuildContext context) => switch (this) {
    .translation => context.l10n.translationHint,
    .transliteration => context.l10n.transliterationHint,
    .reward => context.l10n.rewardHint,
  };
}

extension on TextPlace {
  String title(BuildContext context) => switch (this) {
    .quran => context.l10n.navQuran,
    .athkar => context.l10n.navAthkar,
    .counter => context.l10n.counter,
  };
}

/// What stands under the Arabic at one place, and only there.
class WordsChips extends ConsumerWidget {
  const new(this.place, {this.offered = Words.values, super.key});
  final TextPlace place;

  /// The texts on the page may lack some of them.
  final Iterable<Words> offered;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.sm),
    child: Column(
      crossAxisAlignment: .stretch,
      spacing: 6,
      children: [
        Text(
          context.l10n.belowArabic,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.xs,
          children: [
            for (final words in offered)
              if (words.places.contains(place))
                FilterChip(
                  label: Text(words.title(context)),
                  selected: ref.shows(context, words, place),
                  onSelected: (on) => ref._show(words, [place], on),
                ),
          ],
        ),
      ],
    ),
  );
}

/// One switch for the whole app, and under it the places one by one.
class WordsEverywhere extends ConsumerWidget {
  const new(this.words, {super.key});
  final Words words;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = [
      for (final place in words.places)
        if (ref.shows(context, words, place)) place,
    ];
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        SettingSwitch(
          title: words.title(context),
          subtitle: words.hint(context),
          value: shown.isNotEmpty,
          onChanged: (on) => ref._show(words, words.places, on),
        ),
        if (shown.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Wrap(
              spacing: Space.sm,
              runSpacing: Space.xs,
              children: [
                for (final place in words.places)
                  FilterChip(
                    label: Text(
                      place.title(context),
                      // The same places stand under each switch.
                      semanticsLabel:
                          '${words.title(context)}, ${place.title(context)}',
                    ),
                    selected: shown.contains(place),
                    onSelected: (on) => ref._show(words, [place], on),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The size of what stands under the Arabic, in percent of the normal one.
class BelowSizeTile extends ConsumerWidget {
  const new({required this.value, required this.onChanged, super.key});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SliderTile(
    label: context.l10n.sizeBelowArabic,
    value: value.toDouble(),
    format: (v) => ref.formatter(context).percent(v / 100),
    min: AppearanceSettings.minBelowSize.toDouble(),
    max: AppearanceSettings.maxBelowSize.toDouble(),
    step: 10,
    defaultValue: AppearanceSettings.defaultBelowSize.toDouble(),
    onChanged: (v) => onChanged(v.round()),
  );
}

extension on WidgetRef {
  void _show(Words words, List<TextPlace> places, bool isShown) => change(
    (s) => s.copyWith(
      appearance: s.appearance.show(words, places, isShown: isShown),
    ),
  );
}
