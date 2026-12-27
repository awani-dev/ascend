import 'dart:async';

import 'package:ascend/core/controls/choice_chips.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The number of a footnote, such as "[4]".
final footnoteMark = RegExp(r'\[\d+\]');

extension MeaningNames on QuranMeaning {
  String title(BuildContext context) => switch (this) {
    .english => context.l10n.translation,
    .muyassar => context.readsArabic ? 'التفسير الميسر' : 'Al-Muyassar',
    .mukhtasar => context.readsArabic ? 'المختصر في التفسير' : 'Al-Mukhtasar',
  };

  /// What QuranEnc.com asks to be named wherever its texts appear.
  String source(BuildContext context) =>
      '${context.readsArabic ? publisherArabic : publisher} · '
      'QuranEnc.com $version';
}

extension MeaningSize on WidgetRef {
  /// Grows with the verse above it, but less.
  double get meaningSize => watch(
    settingsProvider.select(
      (s) => (10 + s.quran.fontSize / 4) * s.quran.belowSize / 100,
    ),
  );
}

/// The English of a verse, word for word as published.
class VerseTranslation extends ConsumerWidget {
  const new(this.ayah, {super.key});
  final Ayah ayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final size = ref.meaningSize;
    final parts = <TextSpan>[];
    ayah.meanings[QuranMeaning.english]!.splitMapJoin(
      footnoteMark,
      // The brackets of the translator look the same otherwise.
      onMatch: (mark) {
        parts.add(
          TextSpan(
            text: mark[0],
            style: TextStyle(color: colors.primary, fontSize: size * 0.7),
          ),
        );
        return '';
      },
      onNonMatch: (words) {
        parts.add(TextSpan(text: words));
        return '';
      },
    );
    return Text.rich(
      TextSpan(children: parts),
      textDirection: TextDirection.ltr,
      // So that a short one can stand in the middle, as its verse does.
      textWidthBasis: TextWidthBasis.longestLine,
      style: ref.translationStyle(size, color: colors.onSurface),
    );
  }
}

/// Opens the translation and the commentaries of [ayah], at [opened] or at the
/// one read last.
Future<void> showMeaning(
  BuildContext context,
  Ayah ayah,
  Surah surah, {
  QuranMeaning? opened,
}) => showSheet(context, (_) => _MeaningSheet(ayah, surah, opened));

class _MeaningSheet extends ConsumerStatefulWidget {
  const new(this.ayah, this.surah, this.opened);

  final Ayah ayah;
  final Surah surah;
  final QuranMeaning? opened;

  @override
  ConsumerState<_MeaningSheet> createState() => _MeaningSheetState();
}

class _MeaningSheetState extends ConsumerState<_MeaningSheet> {
  late QuranMeaning? _picked =
      widget.opened ?? ref.read(settingsProvider).quran.meaning;

  @override
  Widget build(BuildContext context) {
    final ayah = widget.ayah;
    final colors = Theme.of(context).colorScheme;
    final offered = [
      if (ref.shows(context, Words.translation, TextPlace.quran))
        QuranMeaning.english,
      QuranMeaning.muyassar,
      QuranMeaning.mukhtasar,
    ];
    final shown = offered.contains(_picked) ? _picked! : offered.first;
    final text = ayah.meanings[shown]!;
    final size = ref.meaningSize;
    return SheetBody(
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: Space.md,
        children: [
          SectionHeading(
            ref
                .formatter(context)
                .digits('${widget.surah.name(context)} ${ayah.ref.ayah}'),
          ),
          ChoiceChips(
            {for (final meaning in offered) meaning: meaning.title(context)},
            chosen: shown,
            onChosen: (meaning) {
              setState(() => _picked = meaning);
              ref.change(
                (s) => s.copyWith(quran: s.quran.copyWith(meaning: meaning)),
              );
            },
          ),
          if (shown == .english) ...[
            VerseTranslation(ayah),
            if (ayah.footnotes.isNotEmpty)
              Text(
                ayah.footnotes,
                textDirection: TextDirection.ltr,
                style: ref.translationStyle(
                  size * 0.85,
                  color: colors.onSurfaceVariant,
                ),
              ),
          ] else
            Text(
              text,
              textDirection: TextDirection.rtl,
              style: ref.arabicStyle(
                text,
                size * 1.2,
                height: 1.8,
                color: colors.onSurface,
              ),
            ),
          HintText(shown.source(context)),
        ],
      ),
    );
  }
}

/// Opens the meaning of a verse from the page that shows it.
class MeaningButton extends StatelessWidget {
  const new(this.ayah, this.surah, {super.key});

  final Ayah ayah;
  final Surah surah;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => unawaited(showMeaning(context, ayah, surah)),
    icon: const Icon(Icons.menu_book_outlined),
    label: Text(context.l10n.meaningAndTafsir),
  );
}
