import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/controls/words_switches.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/font_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _arabicSample =
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ';

/// The font and size of the athkar, with a sample that changes as you drag.
class AthkarTextSettings extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    void set(AppearanceSettings value) =>
        ref.change((s) => s.copyWith(appearance: value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FontTile<ArabicFont>(
          label: l10n.arabicFont,
          value: appearance.arabicFont,
          fonts: ArabicFont.values,
          sample: _arabicSample,
          onChanged: (v) => set(appearance.copyWith(arabicFont: v)),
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
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _arabicSample,
              key: const ValueKey('athkar-sample'),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              // The same style as the reading page.
              style: ref.arabicStyle(
                _arabicSample,
                appearance.athkarFontSize,
                height: 1.95,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
        const TranslationSwitch(),
        const TransliterationSwitch(),
      ],
    );
  }
}
