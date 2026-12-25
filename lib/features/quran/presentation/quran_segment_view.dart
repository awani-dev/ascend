import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_actions.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/zad/presentation/hifz_add_sheet.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class QuranSegmentView extends ConsumerStatefulWidget {
  const new({
    required this.segment,
    required this.surah,
    required this.startsPage,
    required this.highlighted,
    required this.onBuilt,
    required this.onGone,
    super.key,
  });

  final QuranSegment segment;
  final Surah surah;
  final bool startsPage;
  final int? highlighted;
  final ValueChanged<BuildContext> onBuilt;
  final ValueChanged<BuildContext> onGone;

  @override
  ConsumerState<QuranSegmentView> createState() => _QuranSegmentViewState();
}

class _QuranSegmentViewState extends ConsumerState<QuranSegmentView> {
  final Map<int, TapGestureRecognizer> _taps = {};

  /// The verse whose actions are open.
  int? _selected;

  @override
  void initState() {
    super.initState();
    widget.onBuilt(context);
  }

  @override
  void dispose() {
    widget.onGone(context);
    for (final tap in _taps.values) {
      tap.dispose();
    }
    super.dispose();
  }

  bool _isMarked(int ayah) =>
      ayah == _selected || (_selected == null && ayah == widget.highlighted);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final quran = ref.watch(settingsProvider.select((s) => s.quran));
    final loaded = ref.watch(segmentAyahsProvider(widget.segment));
    final ayahs = loaded.value ?? const [];
    final bookmarked = {
      for (final b
          in ref.watch(bookmarksProvider).value ?? const <QuranBookmark>[])
        if (b.ref.surah == widget.segment.surah) b.ref.ayah,
    };
    final style = ref.quranStyle(
      quran.fontSize,
      height: 2.1,
      color: colors.onSurface,
    );
    final opening = widget.segment.firstAyah == 1;
    final basmala = opening ? ayahs.firstOrNull?.layoutParts.basmala : null;

    List<InlineSpan> spans(Ayah ayah, {required bool tappable}) => [
      TextSpan(
        text: ayah.layoutParts.body,
        recognizer: tappable ? _tap(ayah) : null,
        style: tappable && _isMarked(ayah.ref.ayah)
            ? TextStyle(
                backgroundColor: colors.primaryContainer,
                color: colors.onPrimaryContainer,
              )
            : null,
      ),
      TextSpan(
        text: ' ${ayahMarker(ayah.ref.ayah)} ',
        recognizer: tappable ? _tap(ayah) : null,
        style: TextStyle(
          // Other fonts may put the number beside the sign.
          fontFamily: QuranFont.amiriQuran.family,
          color: bookmarked.contains(ayah.ref.ayah)
              ? colors.onTertiaryContainer
              : !tappable && _isMarked(ayah.ref.ayah)
              ? colors.onPrimaryContainer
              : colors.primary,
          backgroundColor: bookmarked.contains(ayah.ref.ayah)
              ? colors.tertiaryContainer
              : null,
        ),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.startsPage) _PageBreak(page: widget.segment.page),
          if (opening) _SurahHeading(surah: widget.surah),
          if (!loaded.hasValue)
            Unread.row(
              hasFailed: loaded.hasError,
              onRetry: () =>
                  ref.invalidate(segmentAyahsProvider(widget.segment)),
            ),
          if (basmala != null)
            Text(
              basmala,
              style: style,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
            ),
          if (ayahs.isEmpty)
            // Holds roughly the right space until the verses arrive.
            SizedBox(height: quran.fontSize * 20)
          else if (quran.layout == QuranLayout.flowing)
            Text.rich(
              TextSpan(
                children: [
                  for (final ayah in ayahs) ...spans(ayah, tappable: true),
                ],
              ),
              style: style,
              textAlign: TextAlign.justify,
              textDirection: TextDirection.rtl,
            )
          else
            for (final ayah in ayahs) ...[
              Material(
                color: _isMarked(ayah.ref.ayah)
                    ? colors.primaryContainer
                    : colors.surface,
                borderRadius: Corners.field,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => unawaited(_showActions(ayah)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    child: Text.rich(
                      TextSpan(children: spans(ayah, tappable: false)),
                      style: _isMarked(ayah.ref.ayah)
                          ? style.copyWith(color: colors.onPrimaryContainer)
                          : style,
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                ),
              ),
              if (ayah != ayahs.last) const Divider(height: 9),
            ],
        ],
      ),
    );
  }

  TapGestureRecognizer _tap(Ayah ayah) => _taps.putIfAbsent(
    ayah.ref.ayah,
    () => TapGestureRecognizer()..onTap = () => unawaited(_showActions(ayah)),
  );

  Future<void> _showActions(Ayah ayah) async {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final bookmarks = await ref.read(bookmarksProvider.future);
    final isMarked = bookmarks.any((b) => b.ref == ayah.ref);
    if (!mounted) return;
    setState(() => _selected = ayah.ref.ayah);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: StarBadge(format.digits(ayah.ref.ayah)),
                title: Text(
                  format.digits(
                    '${widget.surah.name(context)} ${ayah.ref.ayah}',
                  ),
                ),
                subtitle: Text(
                  format.digits(
                    '${l10n.juzNumber(ayah.juz)} · '
                    '${l10n.pageNumber(ayah.page)}',
                  ),
                ),
              ),
              ListTile(
                leading: Icon(
                  isMarked
                      ? Icons.bookmark_remove_outlined
                      : Icons.bookmark_add_outlined,
                ),
                title: Text(isMarked ? l10n.removeBookmark : l10n.addBookmark),
                onTap: () async {
                  Navigator.of(sheet).pop();
                  await toggleBookmark(ref, ayah.ref, isMarked: isMarked);
                },
              ),
              if (ref.read(settingsProvider).zad.isShown)
                ListTile(
                  leading: const Icon(Icons.school_outlined),
                  title: Text(l10n.memorizeFromHere),
                  onTap: () async {
                    Navigator.of(sheet).pop();
                    await showAddVerses(context, from: ayah.ref);
                  },
                ),
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: Text(l10n.copyVerse),
                onTap: () async {
                  Navigator.of(sheet).pop();
                  await copyAyah(context, ayah, widget.surah);
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: Text(l10n.share),
                onTap: () async {
                  Navigator.of(sheet).pop();
                  await shareAyah(ayah, widget.surah);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() => _selected = null);
  }
}

/// Marks where a page of the printed Quran begins.
class _PageBreak extends ConsumerWidget {
  const new({required this.page});
  final int page;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              ref.formatter(context).digits(context.l10n.pageNumber(page)),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}

class _SurahHeading extends ConsumerWidget {
  const new({required this.surah});
  final Surah surah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    return Container(
      margin: const EdgeInsets.only(top: 20, bottom: 12),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: Corners.card,
        border: Border.all(color: colors.primary, width: 1.4),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: Corners.inner,
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Row(
          children: [
            StarBadge(format.digits(surah.number)),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                children: [
                  Text(
                    surah.nameArabic,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    surah.about(context, format),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            // Keeps the name in the middle.
            const SizedBox(width: 52),
          ],
        ),
      ),
    );
  }
}
