import 'dart:async';
import 'dart:math';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/away_bar.dart';
import 'package:ascend/features/quran/presentation/ayah_reader.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/quran_segment_view.dart';
import 'package:ascend/features/quran/presentation/reader_bar.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/platform/device_platform.dart';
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
    AyahOrder order,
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
    final order = ref.watch(ayahOrderProvider).value;
    ref.watch(readingsProvider.select((r) => r.hasValue));
    final hasFailed =
        ref.watch(segmentsProvider.select((s) => s.hasError)) ||
        ref.watch(ayahOrderProvider.select((o) => o.hasError)) ||
        ref.watch(readingsProvider.select((r) => r.hasError));
    final reading = ref.read(readingsProvider).value?.current;
    final quarters = ref.watch(quartersProvider).value ?? const [];
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    final page = ref.watch(settingsProvider.select((s) => s.quran.page));
    final layout = ref.watch(settingsProvider.select((s) => s.quran.layout));
    final isReady = segments != null && order != null && reading != null;
    return Theme(
      data: AscendTheme.page(Theme.of(context), appearance, page),
      child: !isReady
          ? Scaffold(
              appBar: AppBar(),
              body: Unread(
                hasFailed: hasFailed,
                onRetry: () => ref
                  ..invalidate(segmentsProvider)
                  ..invalidate(surahsProvider)
                  ..invalidate(readingsProvider),
              ),
            )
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
  final AyahOrder order;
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
        .read(readingProgressProvider.notifier)
        .recordRead(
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
    Widget segment(int index) => QuranSegmentView(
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
