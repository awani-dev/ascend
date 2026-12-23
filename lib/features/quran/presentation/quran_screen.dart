import 'dart:async';

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/goal_card.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/quran_sheets.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/quran/presentation/readings_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class QuranScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends ConsumerState<QuranScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final surahs = ref.watch(surahsProvider).value ?? const [];
    final resume = ref.watch(settingsProvider.select((s) => s.quran.resume));
    final reading = ref.watch(readingsProvider).value?.current;
    final query = _query.trim();
    return DefaultTabController(
      length: 3,
      child: PageFrame(
        body: BackToTop(
          isNested: true,
          child: ReadableWidth(
            child: NestedScrollView(
              headerSliverBuilder: (_, _) => [
                PageTitleBar(title: l10n.navQuran),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: SearchBar(
                      hintText: l10n.searchQuran,
                      elevation: const WidgetStatePropertyAll(0),
                      leading: const Icon(Icons.search_outlined),
                      trailing: [
                        IconButton(
                          tooltip: l10n.goTo,
                          icon: const Icon(Icons.find_in_page_outlined),
                          onPressed: () async {
                            final to = await showGoTo(
                              context,
                              at: reading?.place,
                            );
                            if (to != null && context.mounted) {
                              openAyah(context, to);
                            }
                          },
                        ),
                      ],
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                ),
                if (query.isEmpty) ...[
                  if (resume && reading != null && surahs.isNotEmpty)
                    SliverToBoxAdapter(
                      child: _ContinueCard(surahs: surahs, reading: reading),
                    ),
                  if (surahs.isNotEmpty)
                    SliverToBoxAdapter(child: GoalCard(surahs: surahs)),
                  const SliverToBoxAdapter(child: _Tabs()),
                ],
              ],
              body: query.isNotEmpty
                  ? _SearchResults(query: query, surahs: surahs)
                  : TabBarView(
                      children: [
                        _SurahList(surahs: surahs),
                        _JuzList(surahs: surahs),
                        _BookmarkList(surahs: surahs),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The three ways into the Quran, as one rounded switch.
class _Tabs extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: TabBar(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: colors.secondaryContainer,
          borderRadius: BorderRadius.circular(24),
        ),
        splashBorderRadius: BorderRadius.circular(24),
        labelColor: colors.onSecondaryContainer,
        unselectedLabelColor: colors.onSurfaceVariant,
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        tabs: [
          for (final label in [l10n.surahs, l10n.juz, l10n.bookmarks])
            Tab(
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
            ),
        ],
      ),
    );
  }
}

/// Goes on in the current reading, shows how far it is, and leads to the
/// others.
class _ContinueCard extends ConsumerWidget {
  const new({required this.surahs, required this.reading});

  final List<Surah> surahs;
  final Reading reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final at = reading.place;
    final isNew = reading.last == null;
    final progress = ref.watch(readingProvider).value;
    final total = surahs.fold(0, (sum, surah) => sum + surah.ayahCount);
    final part = (progress?.read.length ?? 0) / total;
    final surah = surahs[at.surah - 1];
    final segments = ref.watch(segmentsProvider).value ?? const [];
    final quarters = ref.watch(quartersProvider).value ?? const [];
    final page = segments.isEmpty ? null : segments.pageOf(at);
    final color = colors.onPrimaryContainer;
    final isArabic = context.readsArabic;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        color: colors.primaryContainer,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => continueReading(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isNew ? l10n.startReading : l10n.continueReading,
                      style: theme.textTheme.labelLarge?.copyWith(color: color),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: color,
                        minimumSize: const Size(48, 48),
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => unawaited(showReadings(context)),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.unfold_more_outlined),
                      label: Text(
                        reading.nameIn(context),
                        semanticsLabel:
                            '${l10n.readings}, ${reading.nameIn(context)}',
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isNew && at.ayah == 1
                                ? surah.name(context)
                                : placeName(context, format, surahs, at),
                            style: displayFont(theme.textTheme.headlineSmall)
                                ?.copyWith(color: color),
                          ),
                          if (page != null)
                            Text(
                              format.digits(
                                [
                                  l10n.pageNumber(page),
                                  if (quarters.isNotEmpty)
                                    l10n.juzNumber(quarters.juzOf(at)),
                                ].join(' · '),
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: color,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ExcludeSemantics(
                      child: StarBackdrop(
                        size: 96,
                        color: color,
                        child: isArabic
                            // The name is already beside it.
                            ? FittedBox(
                                child: Text(
                                  format.digits(surah.number),
                                  style: displayFont(
                                    theme.textTheme.headlineMedium,
                                  )?.copyWith(color: color),
                                ),
                              )
                            : _ArabicName(
                                surah.nameArabic,
                                size: 32,
                                color: color,
                              ),
                      ),
                    ),
                  ],
                ),
                if (!isNew) ...[
                  const SizedBox(height: 14),
                  Row(
                    spacing: 12,
                    children: [
                      Expanded(
                        child: ExcludeSemantics(
                          child: LinearProgressIndicator(
                            value: part,
                            minHeight: 6 * ref.progressThickness,
                            borderRadius: BorderRadius.circular(8),
                            color: color,
                            backgroundColor: color.withValues(alpha: 0.22),
                          ),
                        ),
                      ),
                      Text(
                        format.percent(part),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The name of a surah in Arabic. Large text must leave room for the rest.
class _ArabicName extends StatelessWidget {
  const new(this.name, {this.size = 24, this.color});

  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 110),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        name,
        style: TextStyle(fontFamily: 'Amiri', fontSize: size, color: color),
      ),
    ),
  );
}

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                  borderRadius: BorderRadius.circular(8),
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

class _SurahList extends ConsumerWidget {
  const new({required this.surahs});
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final isArabic = context.readsArabic;
    final progress = ref.watch(readingProvider).value;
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
          trailing: isArabic ? null : _ArabicName(surah.nameArabic),
          onTap: () => openAyah(context, (surah: surah.number, ayah: 1)),
        );
      },
    );
  }
}

/// Each juz opens with one tap. Its eight quarters unfold below it.
class _JuzList extends ConsumerStatefulWidget {
  const new({required this.surahs});
  final List<Surah> surahs;

  @override
  ConsumerState<_JuzList> createState() => _JuzListState();
}

class _JuzListState extends ConsumerState<_JuzList> {
  int? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final surahs = widget.surahs;
    final quarters = ref.watch(quartersProvider).value ?? const [];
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

class _BookmarkList extends ConsumerWidget {
  const new({required this.surahs});
  final List<Surah> surahs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bookmarks = ref.watch(bookmarksProvider).value ?? const [];
    if (bookmarks.isEmpty || surahs.isEmpty) {
      return EmptyState(
        icon: Icons.bookmark_border_outlined,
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
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.bookmarkRemoved),
            persist: false,
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () async {
                await quran.addBookmark(bookmark);
                container.invalidate(bookmarksProvider);
              },
            ),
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

class _SearchResults extends ConsumerWidget {
  const new({required this.query, required this.surahs});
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
    final verses = ref.watch(quranSearchProvider(query)).value ?? const [];
    if (names.isEmpty && verses.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_outlined,
        text: context.l10n.noResults,
      );
    }
    return ListView.builder(
      padding: _listPadding,
      itemCount: names.length + verses.length,
      itemBuilder: (context, index) {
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
