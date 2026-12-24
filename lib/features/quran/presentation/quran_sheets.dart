import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/font_tile.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The start of the first surah's second verse, as published.
const _ayahSample = 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَـٰلَمِينَ';

/// Lets the user pick a page or a juz. [at] is where they are now.
Future<AyahRef?> showGoTo(BuildContext context, {AyahRef? at}) =>
    showModalBottomSheet<AyahRef>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _GoToSheet(at: at),
    );

class _GoToSheet extends ConsumerStatefulWidget {
  const new({required this.at});
  final AyahRef? at;

  @override
  ConsumerState<_GoToSheet> createState() => _GoToSheetState();
}

class _GoToSheetState extends ConsumerState<_GoToSheet> {
  int? _page;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final segments = ref.watch(segmentsProvider).value ?? const [];
    final surahs = ref.watch(surahsProvider).value ?? const [];
    final quarters = ref.watch(quartersProvider).value ?? const [];
    if (segments.isEmpty || surahs.isEmpty) return const SizedBox(height: 200);
    final current = switch (widget.at) {
      final at? => segments.pageOf(at),
      null => 1,
    };
    final page = _page ?? current;
    final first = segments.firstWhere((s) => s.page >= page);
    final target = (surah: first.surah, ayah: first.firstAyah);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.goTo, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            SliderTile(
              label: l10n.page,
              value: page.toDouble(),
              format: (v) => format.digits(v.round()),
              min: 1,
              max: segments.last.page.toDouble(),
              defaultValue: current.toDouble(),
              onChanged: (v) => setState(() => _page = v.round()),
            ),
            const SizedBox(height: 4),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(target),
              child: Text(placeName(context, format, surahs, target)),
            ),
            if (quarters.length == 240) ...[
              const SizedBox(height: 20),
              Text(l10n.juz, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var juz = 1; juz <= 30; juz++)
                    Semantics(
                      label: format.digits(l10n.juzNumber(juz)),
                      excludeSemantics: true,
                      button: true,
                      onTap: () =>
                          Navigator.of(context)
                              .pop(quarters[(juz - 1) * 8].start),
                      child: SizedBox(
                        width: 52,
                        height: 48,
                        child: FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.all(6),
                          ),
                          onPressed: () =>
                              Navigator.of(context)
                                  .pop(quarters[(juz - 1) * 8].start),
                          child: FittedBox(child: Text(format.digits(juz))),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Font, size, layout and page colour, with a sample that follows them.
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
        ExcludeSemantics(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            decoration: BoxDecoration(
              color: page.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Text(
              _ayahSample,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: ref.quranStyle(
                quran.fontSize,
                height: 2,
                color: page.colorScheme.onSurface,
              ),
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
