import 'dart:async';

import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final surahsProvider = FutureProvider<List<Surah>>(
  (ref) => ref.watch(servicesProvider).quran.surahs(),
);

final segmentsProvider = FutureProvider<List<QuranSegment>>(
  (ref) => ref.watch(servicesProvider).quran.segments(),
);

final quartersProvider = FutureProvider<List<QuranDivision>>(
  (ref) => ref.watch(servicesProvider).quran.quarters(),
);

final bookmarksProvider = FutureProvider<List<QuranBookmark>>(
  (ref) => ref.watch(servicesProvider).quran.bookmarks(),
);

final lastReadProvider = FutureProvider<AyahRef?>(
  (ref) => ref.watch(servicesProvider).quran.lastRead(),
);

final segmentAyahsProvider = FutureProvider.autoDispose
    .family<List<Ayah>, QuranSegment>(
      (ref, segment) => ref.watch(servicesProvider).quran.ayahs(segment),
    );

final ayahProvider = FutureProvider.autoDispose.family<Ayah?, AyahRef>((
  ref,
  at,
) async {
  final found = await ref.watch(servicesProvider).quran.ayahs((
    surah: at.surah,
    page: 0,
    firstAyah: at.ayah,
    lastAyah: at.ayah,
  ));
  return found.firstOrNull;
});

final quranSearchProvider = FutureProvider.autoDispose
    .family<List<Ayah>, String>(
      (ref, query) => ref.watch(servicesProvider).quran.search(query),
    );

void openAyah(BuildContext context, AyahRef ref) =>
    unawaited(context.push('/read/${ref.surah}/${ref.ayah}'));

extension SurahName on Surah {
  String name(BuildContext context) =>
      context.readsArabic ? nameArabic : nameLatin;

  /// Where it was revealed and its length, after its meaning in English. A
  /// row has room for two of the three.
  String about(BuildContext context, Formatter format, {bool isRow = false}) {
    final l10n = context.l10n;
    final hasMeaning = context.languageCode == 'en';
    return [
      if (hasMeaning) meaning,
      if (!isRow || !hasMeaning)
        if (isMeccan) l10n.meccan else l10n.medinan,
      format.digits(l10n.ayahCount(ayahCount)),
    ].join(' · ');
  }
}

/// "Al-Baqara 255", in the language of the app.
String placeName(
  BuildContext context,
  Formatter format,
  List<Surah> surahs,
  AyahRef ref,
) => format.digits('${surahs[ref.surah - 1].name(context)} ${ref.ayah}');
