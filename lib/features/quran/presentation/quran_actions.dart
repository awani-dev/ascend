import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/verse_meaning.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/sharing/presentation/image_sheet.dart';
import 'package:ascend/features/zad/presentation/hifz_add_sheet.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// End-of-verse sign followed by the number in Arabic-Indic digits, which the
/// Quran font draws as one ornament.
String ayahMarker(int ayah) =>
    '\u06DD${String.fromCharCodes('$ayah'.codeUnits.map((c) => c + 0x0630))}';

/// Other fonts may put the number beside the sign.
final ayahMarkerStyle = TextStyle(fontFamily: QuranFont.amiriQuran.family);

Future<void> toggleBookmark(
  WidgetRef ref,
  AyahRef at, {
  required bool isMarked,
}) async {
  // The page may be gone before the write is done.
  final container = ProviderScope.containerOf(ref.context, listen: false);
  final services = ref.read(servicesProvider);
  isMarked
      ? await services.quran.removeBookmark(at)
      : await services.quran.addBookmark(
          QuranBookmark(ref: at, createdAt: services.clock.nowUtc()),
        );
  container.invalidate(bookmarksProvider);
}

/// The published texts, unchanged, each with its source below.
String _quote(BuildContext context, WidgetRef ref, Ayah ayah, Surah surah) => [
  '${ayah.text}\n(${surah.nameArabic} ${ayah.ref.ayah})',
  if (ref.shows(context, Words.translation, TextPlace.quran)) ...[
    ayah.meanings[QuranMeaning.english]!,
    if (ayah.footnotes.isNotEmpty) ayah.footnotes,
    '(${QuranMeaning.english.source(context)})',
  ],
].join('\n\n');

Future<void> shareAyah(
  BuildContext context,
  WidgetRef ref,
  Ayah ayah,
  Surah surah,
) => shareText(_quote(context, ref, ayah, surah));

Future<void> imageAyah(BuildContext context, Ayah ayah, Surah surah) {
  // The basmala before a surah is not part of its first verse.
  final (:basmala, :body) = ayah.layoutParts;
  return showImageSheet(
    context,
    (
      arabic: body,
      latin: null,
      // The footnotes have no room, so their marks would lead nowhere.
      words: ayah.meanings[QuranMeaning.english]!.replaceAll(footnoteMark, ''),
      source: '${surah.name(context)} ${ayah.ref.ayah}',
      wordsSource: QuranMeaning.english.source(context),
      reward: null,
      reference: null,
    ),
    place: TextPlace.quran,
    basmala: basmala,
  );
}

Future<void> copyAyah(
  BuildContext context,
  WidgetRef ref,
  Ayah ayah,
  Surah surah,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final done = context.l10n.copied;
  await Clipboard.setData(
    ClipboardData(text: _quote(context, ref, ayah, surah)),
  );
  messenger.showSnackBar(SnackBar(content: Text(done)));
}

/// What can be done with a verse, beside each other.
class AyahActions extends ConsumerWidget {
  const new({required this.ayah, required this.surah, super.key});

  final Ayah ayah;
  final Surah surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isMarked =
        ref.watch(bookmarksProvider).value?.any((b) => b.ref == ayah.ref) ??
        false;
    return Wrap(
      alignment: .center,
      // All five fit beside each other on the narrowest phones.
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        IconButton.filledTonal(
          tooltip: isMarked ? l10n.removeBookmark : l10n.addBookmark,
          onPressed: () =>
              unawaited(toggleBookmark(ref, ayah.ref, isMarked: isMarked)),
          icon: Icon(
            isMarked
                ? Icons.bookmark_added_outlined
                : Icons.bookmark_add_outlined,
          ),
        ),
        if (ref.watch(settingsProvider.select((s) => s.zad.isShown))) ...[
          IconButton.filledTonal(
            tooltip: l10n.memorizeFromHere,
            onPressed: () => unawaited(showAddVerses(context, from: ayah.ref)),
            icon: const Icon(Icons.school_outlined),
          ),
        ],
        IconButton.filledTonal(
          tooltip: l10n.copyVerse,
          onPressed: () => unawaited(copyAyah(context, ref, ayah, surah)),
          icon: const Icon(Icons.copy_outlined),
        ),
        IconButton.filledTonal(
          tooltip: l10n.share,
          onPressed: () => unawaited(shareAyah(context, ref, ayah, surah)),
          icon: const Icon(Icons.share_outlined),
        ),
        IconButton.filledTonal(
          tooltip: l10n.asImage,
          onPressed: () => unawaited(imageAyah(context, ayah, surah)),
          icon: const Icon(Icons.image_outlined),
        ),
      ],
    );
  }
}
