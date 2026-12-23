import 'dart:async';
import 'dart:math';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/away_bar.dart';
import 'package:ascend/features/quran/presentation/ayah_reader.dart';
import 'package:ascend/features/quran/presentation/quran_actions.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reader_bar.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Goes on in the current reading, or opens the Quran at [lookUp]. Only the
/// first keeps the place and counts verses.
class QuranReaderScreen extends ConsumerStatefulWidget {
  const new({this.lookUp, super.key});
  final AyahRef? lookUp;

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  /// The verse on screen, which another layout goes on from.
  late AyahRef? _at = widget.lookUp;
  late final DevicePlatform _device = ref.read(servicesProvider).device;

  @override
  void initState() {
    super.initState();
    if (ref.read(settingsProvider).quran.keepAwake) {
      unawaited(_device.keepScreenOn(enabled: true));
    }
  }

  @override
  void dispose() {
    unawaited(_device.keepScreenOn(enabled: false));
    super.dispose();
  }

  /// The last verse read. A page that was finished gives way to the next one,
  /// and the end of the Quran to its beginning.
  static AyahRef _resume(
    Reading reading,
    VerseOrder order,
    List<QuranSegment> segments,
    QuranLayout layout,
  ) {
    final last = reading.last;
    if (last == null) return reading.start;
    final isDone = layout == QuranLayout.ayah
        ? order.indexOf(last) == order.total - 1
        : segments[segments.indexOfAyah(last)].lastAyah == last.ayah;
    return isDone ? order.next(reading) : last;
  }

  @override
  Widget build(BuildContext context) {
    final segments = ref.watch(segmentsProvider).value;
    final order = ref.watch(verseOrderProvider).value;
    ref.watch(readingsProvider.select((r) => r.hasValue));
    final reading = ref.read(readingsProvider).value?.current;
    final quarters = ref.watch(quartersProvider).value ?? const [];
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    final page = ref.watch(settingsProvider.select((s) => s.quran.page));
    final layout = ref.watch(settingsProvider.select((s) => s.quran.layout));
    final isReady = segments != null && order != null && reading != null;
    return Theme(
      data: AscendTheme.page(Theme.of(context), appearance, page),
      child: !isReady
          ? Scaffold(appBar: AppBar())
          : layout == QuranLayout.ayah
          ? AyahReader(
              start: _at ??= _resume(reading, order, segments, layout),
              order: order,
              segments: segments,
              quarters: quarters,
              tracks: widget.lookUp == null,
              onMoved: (at) => _at = at,
            )
          : _PageReader(
              start: _at ??= _resume(reading, order, segments, layout),
              order: order,
              segments: segments,
              quarters: quarters,
              tracks: widget.lookUp == null,
              onMoved: (at) => _at = at,
            ),
    );
  }
}

/// Continuous vertical reading. Verses load a page at a time in both
/// directions from the starting verse, which sits at the scroll origin. The
/// bar leaves while reading on and returns when scrolling back.
class _PageReader extends ConsumerStatefulWidget {
  const new({
    required this.start,
    required this.order,
    required this.segments,
    required this.quarters,
    required this.tracks,
    required this.onMoved,
  });

  final AyahRef start;
  final VerseOrder order;
  final List<QuranSegment> segments;
  final List<QuranDivision> quarters;

  /// Whether this goes on in the current reading.
  final bool tracks;
  final ValueChanged<AyahRef> onMoved;

  @override
  ConsumerState<_PageReader> createState() => _PageReaderState();
}

class _PageReaderState extends ConsumerState<_PageReader> {
  final GlobalKey<State<StatefulWidget>> _center = GlobalKey();
  final GlobalKey<State<StatefulWidget>> _viewport = GlobalKey();

  /// Starts with the first verse just below the bar.
  late final _scroll = ScrollController(
    initialScrollOffset: -readerBarHeight(context),
  );

  /// Segments currently built, used to find the one at the top.
  final Map<int, BuildContext> _built = {};
  int? _top;

  /// How long the top segment has been there.
  final _onTop = Stopwatch()..start();
  bool _showsBar = true;

  /// The verse at the scroll origin, and the one the user asked for.
  late AyahRef _origin = widget.start;
  late AyahRef _target = widget.start;
  late AyahRef _here = widget.start;

  /// Runs at the end of the Quran, which nothing scrolls past.
  Timer? _atEnd;

  @override
  void dispose() {
    _atEnd?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Builds the page again around [at].
  void _moveTo(AyahRef at, {bool mark = false}) {
    setState(() {
      _origin = at;
      if (mark) _target = at;
      _here = at;
      _top = null;
    });
    _showBar(shown: true);
    widget.onMoved(at);
    _onTop.reset();
    if (_scroll.hasClients) _scroll.jumpTo(-readerBarHeight(context));
  }

  /// The status bar comes and goes with the page's own bar.
  void _showBar({required bool shown}) {
    if (shown != _showsBar) setState(() => _showsBar = shown);
    ref
        .read(statusBarProvider.notifier)
        .set(visible: shown || MediaQuery.accessibleNavigationOf(context));
  }

  /// The shortest time in which [segment] can be read.
  static Duration _timeFor(QuranSegment segment) => Duration(
    milliseconds: min((segment.lastAyah - segment.firstAyah + 1) * 1200, 20000),
  );

  Future<void> _count(QuranSegment first, QuranSegment last) async {
    final events = await ref
        .read(readingProvider.notifier)
        .readOn(
          (surah: first.surah, ayah: first.firstAyah),
          (surah: last.surah, ayah: last.lastAyah),
        );
    if (mounted && events != null && events.isNotEmpty) {
      ref.read(hapticsProvider).play(HapticCue.complete);
    }
  }

  void _watchEnd(ScrollMetrics metrics, List<QuranSegment> segments) {
    if (metrics.extentAfter > 8) {
      _atEnd?.cancel();
      _atEnd = null;
    } else {
      final top = segments[_top ?? segments.indexOfAyah(_origin)];
      _atEnd ??= Timer(
        _timeFor(top),
        () => unawaited(_count(top, segments.last)),
      );
    }
  }

  bool _onScroll(ScrollNotification notification, List<QuranSegment> segments) {
    if (notification case UserScrollNotification(:final direction)) {
      final shows = switch (direction) {
        ScrollDirection.reverse => false,
        ScrollDirection.forward => true,
        ScrollDirection.idle => _showsBar,
      };
      _showBar(shown: shows);
    }
    final viewport = _viewport.currentContext?.findRenderObject();
    if (viewport is! RenderBox) return false;
    int? top;
    for (final MapEntry(key: index, value: context) in _built.entries) {
      final box = context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final y = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
      // The first segment whose end is still below the bar.
      if (y + box.size.height > readerBarHeight(context) + 1 &&
          (top == null || index < top)) {
        top = index;
      }
    }
    if (widget.tracks) _watchEnd(notification.metrics, segments);
    final left = _top ?? segments.indexOfAyah(_origin);
    // The clock runs on until another segment is at the top.
    if (top == null || top == left) return false;
    // Scrolled past, unless that was too quick to have read it.
    if (widget.tracks &&
        top == left + 1 &&
        _onTop.elapsed >= _timeFor(segments[left])) {
      unawaited(_count(segments[left], segments[left]));
    }
    _onTop
      ..reset()
      ..start();
    setState(() => _top = top);
    final segment = segments[top];
    _here = (surah: segment.surah, ayah: segment.firstAyah);
    widget.onMoved(_here);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final _PageReader(:segments, :order, :quarters) = widget;
    final surahs = order.surahs;
    // Text of another size would move the page away from where the user was.
    ref.listen(
      settingsProvider.select(
        (s) => (s.quran.fontSize, s.quran.font, s.quran.layout),
      ),
      (_, _) => _moveTo(_here),
    );
    final start = segments.indexOfAyah(_origin);
    final marked = segments.indexOfAyah(_target);
    final top = segments[_top ?? start];
    final at = (surah: top.surah, ayah: top.firstAyah);
    final format = ref.formatter(context);
    // A screen reader needs the bar to stay.
    final showsBar = _showsBar || MediaQuery.accessibleNavigationOf(context);
    Widget segment(int index) => _SegmentView(
      key: ValueKey(index),
      segment: segments[index],
      surah: surahs[segments[index].surah - 1],
      startsPage: index > 0 && segments[index - 1].page != segments[index].page,
      highlighted: index == marked && _target.ayah > 1 ? _target.ayah : null,
      onBuilt: (context) => _built[index] = context,
      // Another copy may already have taken its place.
      onGone: (context) {
        if (identical(_built[index], context)) _built.remove(index);
      },
    );
    return PageFrame(
      hasOwnBar: true,
      body: ClipRect(
        child: Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onTap: () => _showBar(shown: !_showsBar),
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) => _onScroll(n, segments),
                child: Scrollbar(
                  controller: _scroll,
                  child: ReadableWidth(
                    child: CustomScrollView(
                      key: _viewport,
                      controller: _scroll,
                      center: _center,
                      scrollCacheExtent: const ScrollCacheExtent.pixels(1200),
                      slivers: [
                        SliverToBoxAdapter(
                          child: SizedBox(height: readerBarHeight(context)),
                        ),
                        SliverList.builder(
                          itemCount: start,
                          itemBuilder: (_, i) => segment(start - 1 - i),
                        ),
                        SliverList.builder(
                          key: _center,
                          itemCount: segments.length - start,
                          itemBuilder: (_, i) => segment(start + i),
                        ),
                        const SliverPadding(
                          padding: EdgeInsets.only(bottom: 48),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SlidingReaderBar(
              visible: showsBar,
              title: surahs[top.surah - 1].name(context),
              subtitle: format.digits(
                [
                  l10n.pageNumber(top.page),
                  if (quarters.isNotEmpty) l10n.juzNumber(quarters.juzOf(at)),
                ].join(' · '),
              ),
              progress: top.page / segments.last.page,
              at: () => _here,
              onGoTo: (to) => _moveTo(to, mark: true),
            ),
            if (widget.tracks)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AwayBar(
                  order: order,
                  first: at,
                  last: (surah: top.surah, ayah: top.lastAyah),
                  onReturn: (to) => _moveTo(to, mark: true),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SegmentView extends ConsumerStatefulWidget {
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
  ConsumerState<_SegmentView> createState() => _SegmentViewState();
}

class _SegmentViewState extends ConsumerState<_SegmentView> {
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
    final ayahs =
        ref.watch(segmentAyahsProvider(widget.segment)).value ?? const [];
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
                borderRadius: BorderRadius.circular(16),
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
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.primary, width: 1.4),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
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
