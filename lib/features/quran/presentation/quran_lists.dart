import 'dart:async';

import 'package:ascend/core/arabic.dart';
import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// Room for the arrow back to the top.
const _listPadding = EdgeInsets.fromLTRB(8, 4, 8, 72);

/// A surah or a juz. The one being read stands out.
class _Row extends ConsumerWidget {
  const new({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.isCurrent = false,
    this.progress = 0,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool isCurrent;

  /// The part already read. Shown between nothing and all.
  final double progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.fromSTEB(10, 4, 14, 4),
        shape: const RoundedRectangleBorder(borderRadius: Corners.inner),
        tileColor: isCurrent ? colors.surfaceContainerHigh : null,
        leading: leading,
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(color: colors.onSurface),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(subtitle),
            if (progress > 0 && progress < 1)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 4 * ref.progressThickness,
                  borderRadius: Corners.bar,
                  backgroundColor: colors.surfaceContainerHighest,
                  semanticsLabel: context.l10n.progress,
                ),
              ),
          ],
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}

class SurahList extends ConsumerWidget {
  const new({required this.surahs, super.key});
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final isArabic = context.readsArabic;
    final progress = ref.watch(readingProgressProvider).value;
    final current = ref.watch(
      readingsProvider.select((r) => r.value?.current.place.surah),
    );
    return ListView.builder(
      padding: _listPadding,
      itemCount: surahs.length,
      itemBuilder: (context, index) {
        final surah = surahs[index];
        final read = progress?.readIn(surah.number) ?? 0;
        return _Row(
          // The star fills once every verse was read.
          leading: StarBadge(
            format.digits(surah.number),
            filled: read >= surah.ayahCount,
          ),
          title: surah.name(context),
          subtitle: surah.about(context, format, isRow: true),
          progress: read / surah.ayahCount,
          isCurrent: surah.number == current,
          trailing: isArabic ? null : _ArabicSurahName(surah.nameArabic),
          onTap: () => openAyah(context, (surah: surah.number, ayah: 1)),
        );
      },
    );
  }
}

/// Each juz opens with one tap. Its eight quarters unfold below it.
class JuzList extends ConsumerStatefulWidget {
  const new({required this.surahs, super.key});
  final List<Surah> surahs;

  @override
  ConsumerState<JuzList> createState() => _JuzListState();
}

class _JuzListState extends ConsumerState<JuzList> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final surahs = widget.surahs;
    final loaded = ref.watch(quartersProvider);
    final quarters = loaded.value ?? const [];
    if (!loaded.hasValue) {
      return Unread(
        hasFailed: loaded.hasError,
        onRetry: () => ref.invalidate(quartersProvider),
      );
    }
    if (surahs.isEmpty || quarters.isEmpty) return const SizedBox.shrink();
    final current = switch (ref.watch(readingsProvider).value?.current.place) {
      final at? => quarters.juzOf(at),
      null => null,
    };
    return ListView.builder(
      padding: _listPadding,
      itemCount: 30,
      itemBuilder: (context, index) {
        final parts = quarters.sublist(index * 8, index * 8 + 8);
        final name = format.digits(l10n.juzNumber(index + 1));
        final isOpen = _open == index;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Row(
              leading: StarBadge(format.digits(index + 1)),
              title: name,
              subtitle: [
                placeName(context, format, surahs, parts.first.start),
                format.digits(l10n.pageNumber(parts.first.page)),
              ].join(' · '),
              isCurrent: index + 1 == current,
              trailing: IconButton(
                tooltip: l10n.quartersOf(name),
                isSelected: isOpen,
                icon: const Icon(Icons.expand_more_outlined),
                selectedIcon: const Icon(Icons.expand_less_outlined),
                onPressed: () => setState(() => _open = isOpen ? null : index),
              ),
              onTap: () => openAyah(context, parts.first.start),
            ),
            if (isOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final (i, quarter) in parts.indexed)
                        ListTile(
                          minTileHeight: 48,
                          title: Text(
                            format.digits(
                              '${l10n.hizbNumber(index * 2 + i ~/ 4 + 1)}'
                              '${const ['', ' ¼', ' ½', ' ¾'][i % 4]}',
                            ),
                          ),
                          subtitle: Text(
                            placeName(context, format, surahs, quarter.start),
                          ),
                          onTap: () => openAyah(context, quarter.start),
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class BookmarkList extends ConsumerWidget {
  const new({required this.surahs, super.key});
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final loaded = ref.watch(bookmarksProvider);
    final bookmarks = loaded.value ?? const [];
    if (!loaded.hasValue) {
      return Unread(
        hasFailed: loaded.hasError,
        onRetry: () => ref.invalidate(bookmarksProvider),
      );
    }
    if (bookmarks.isEmpty || surahs.isEmpty) {
      return EmptyState(
        icon: Icons.bookmark_border_outlined,
        hue: Hue.amber,
        text: l10n.noBookmarks,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 72),
      children: [
        for (final bookmark in bookmarks)
          _BookmarkCard(
            key: ValueKey(bookmark.ref),
            bookmark: bookmark,
            surahs: surahs,
          ),
      ],
    );
  }
}

class _BookmarkCard extends ConsumerWidget {
  const new({required this.bookmark, required this.surahs, super.key});

  final QuranBookmark bookmark;
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final ayah = ref.watch(ayahProvider(bookmark.ref)).value;
    Future<void> remove() async {
      final messenger = ScaffoldMessenger.of(context);
      // This card is gone by the time the removal can be undone.
      final container = ProviderScope.containerOf(context, listen: false);
      final quran = ref.read(servicesProvider).quran;
      await quran.removeBookmark(bookmark.ref);
      container.invalidate(bookmarksProvider);
      messenger.say(
        l10n.bookmarkRemoved,
        action: (
          label: l10n.undo,
          onTap: () async {
            await quran.addBookmark(bookmark);
            container.invalidate(bookmarksProvider);
          },
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openAyah(context, bookmark.ref),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 6, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      placeName(context, format, surahs, bookmark.ref),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.removeBookmark,
                    icon: Icon(
                      Icons.bookmark_remove_outlined,
                      color: theme.colorScheme.primary,
                    ),
                    onPressed: () => unawaited(remove()),
                  ),
                ],
              ),
              if (ayah != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 14),
                  child: Text(
                    ayah.layoutParts.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: ref.quranStyle(21, height: 2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuranSearchResults extends ConsumerWidget {
  const new({required this.query, required this.surahs, super.key});
  final String query;
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final folded = foldArabic(query);
    final names = surahs
        .where(
          (s) =>
              foldArabic(s.nameArabic).contains(folded) ||
              s.nameLatin.toLowerCase().contains(folded) ||
              s.meaning.toLowerCase().contains(folded),
        )
        .toList();
    final found = ref.watch(quranSearchProvider(query));
    if (found.hasError || (!found.hasValue && names.isEmpty)) {
      return Unread(
        hasFailed: found.hasError,
        onRetry: () => ref.invalidate(quranSearchProvider(query)),
      );
    }
    final hasMore = (found.value?.length ?? 0) > quranSearchLimit;
    final verses =
        found.value?.take(quranSearchLimit).toList() ?? const <Ayah>[];
    if (names.isEmpty && verses.isEmpty) {
      return const EmptyState.search();
    }
    return ListView.builder(
      padding: _listPadding,
      itemCount: names.length + verses.length + (hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == names.length + verses.length) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              format.digits(context.l10n.searchLimited('$quranSearchLimit')),
              textAlign: TextAlign.center,
            ),
          );
        }
        if (index < names.length) {
          final surah = names[index];
          return _Row(
            leading: StarBadge(format.digits(surah.number)),
            title: surah.name(context),
            subtitle: surah.about(context, format, isRow: true),
            onTap: () => openAyah(context, (surah: surah.number, ayah: 1)),
          );
        }
        final ayah = verses[index - names.length];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 6,
          ),
          title: Text(
            ayah.text,
            textDirection: TextDirection.rtl,
            style: ref.quranStyle(21, height: 2),
          ),
          subtitle: Text(placeName(context, format, surahs, ayah.ref)),
          onTap: () => openAyah(context, ayah.ref),
        );
      },
    );
  }
}

/// The name of a surah in Arabic. Large text must leave room for the rest.
class _ArabicSurahName extends StatelessWidget {
  const new(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 110),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(name, style: const TextStyle(fontSize: 21)),
    ),
  );
}
