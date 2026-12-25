import 'dart:async';
import 'dart:math';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/domain/reading_progress.dart';
import 'package:ascend/features/quran/presentation/away_bar.dart';
import 'package:ascend/features/quran/presentation/ayah_page.dart';
import 'package:ascend/features/quran/presentation/ayah_reader_footer.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reader_bar.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One verse fills the page, and a swipe brings the next. In the current
/// reading, a verse that stays in view for a moment counts as read.
class AyahReader extends ConsumerStatefulWidget {
  const new({
    required this.start,
    required this.order,
    required this.segments,
    required this.quarters,
    required this.tracks,
    required this.onMoved,
    super.key,
  });

  final AyahRef start;
  final AyahOrder order;
  final List<QuranSegment> segments;
  final List<QuranDivision> quarters;

  /// Whether this goes on in the current reading.
  final bool tracks;
  final ValueChanged<AyahRef> onMoved;

  @override
  ConsumerState<AyahReader> createState() => _AyahReaderState();
}

class _AyahReaderState extends ConsumerState<AyahReader> {
  late final AyahOrder _order = widget.order;
  late int _index = _order.indexOf(widget.start);
  late final _pages = PageController(initialPage: _index);
  bool _showsBar = true;
  Timer? _dwell;

  /// The verse [_dwell] is waiting for.
  AyahRef? _waiting;
  final List<ReadingEvent> _events = [];

  @override
  void dispose() {
    _dwell?.cancel();
    _pages.dispose();
    super.dispose();
  }

  /// The status bar comes and goes with the page's own bar.
  void _showBar({required bool shown}) {
    if (shown != _showsBar) setState(() => _showsBar = shown);
    ref
        .read(statusBarProvider.notifier)
        .set(visible: shown || MediaQuery.accessibleNavigationOf(context));
  }

  void _onPage(int index) {
    final goesOn = index > _index;
    _dwell?.cancel();
    _waiting = null;
    setState(() => _index = index);
    _showBar(shown: !goesOn);
    widget.onMoved(_order.ayahAt(index));
  }

  /// Starts the clock once the text of the current verse is on screen.
  void _onShown(Ayah ayah) {
    if (!widget.tracks ||
        ayah.ref != _order.ayahAt(_index) ||
        _waiting == ayah.ref) {
      return;
    }
    _waiting = ayah.ref;
    _dwell?.cancel();
    _dwell = Timer(timeToRead(ayah.text), () => unawaited(_count(ayah.ref)));
  }

  Future<void> _count(AyahRef at) async {
    final events = await ref
        .read(readingProgressProvider.notifier)
        .recordRead(at, at);
    if (!mounted || events == null) return;
    ref
        .read(hapticsProvider)
        .play(events.isEmpty ? HapticCue.count : HapticCue.complete);
    if (events.isNotEmpty) setState(() => _events.addAll(events));
  }

  void _turn(int by) {
    final to = _index + by;
    if (to < 0 || to >= _order.total) return;
    final duration = Motion.of(context, Motion.medium);
    duration == Duration.zero
        ? _pages.jumpToPage(to)
        : _pages.animateToPage(to, duration: duration, curve: Motion.curve);
  }

  void _jumpTo(AyahRef to) => _pages.jumpToPage(_order.indexOf(to));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final at = _order.ayahAt(_index);
    final page = widget.segments.pageOf(at);
    final showsBar = _showsBar || MediaQuery.accessibleNavigationOf(context);
    return PageFrame(
      hasOwnBar: true,
      body: ClipRect(
        child: Stack(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              excludeFromSemantics: true,
              onTap: () => _showBar(shown: !_showsBar),
              child: PageView.builder(
                scrollDirection: Axis.vertical,
                controller: _pages,
                itemCount: _order.total,
                onPageChanged: _onPage,
                itemBuilder: (_, index) {
                  final ref = _order.ayahAt(index);
                  return SettlingPage(
                    controller: _pages,
                    index: index,
                    initial: _index,
                    child: AyahPage(
                      at: ref,
                      segment:
                          widget.segments[widget.segments.indexOfAyah(ref)],
                      surah: _order.surahs[ref.surah - 1],
                      isCurrent: index == _index,
                      onShown: _onShown,
                      onTurn: _turn,
                    ),
                  );
                },
              ),
            ),
            SlidingReaderBar(
              visible: showsBar,
              title: _order.surahs[at.surah - 1].name(context),
              subtitle: format.digits(
                [
                  l10n.pageNumber(page),
                  if (widget.quarters.isNotEmpty)
                    l10n.juzNumber(widget.quarters.juzOf(at)),
                ].join(' · '),
              ),
              progress: (_index + 1) / _order.total,
              at: () => _order.ayahAt(_index),
              onGoTo: _jumpTo,
            ),
            if (widget.tracks)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AwayBar(
                  order: _order,
                  first: at,
                  last: at,
                  onReturn: _jumpTo,
                  child: const AyahReaderFooter(),
                ),
              ),
            if (_events.isNotEmpty)
              Positioned.fill(
                child: _Celebration(
                  key: ObjectKey(_events.first),
                  event: _events.first,
                  surahs: _order.surahs,
                  onDone: () => setState(() => _events.removeAt(0)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A star that opens over the page for a moment. A tap closes it.
class _Celebration extends ConsumerStatefulWidget {
  const new({
    required this.event,
    required this.surahs,
    required this.onDone,
    super.key,
  });

  final ReadingEvent event;
  final List<Surah> surahs;
  final VoidCallback onDone;

  @override
  ConsumerState<_Celebration> createState() => _CelebrationState();
}

class _CelebrationState extends ConsumerState<_Celebration> {
  // Long enough to read, and a screen reader needs longer still.
  Timer? _close;

  void _start() => _close ??= Timer(
    Duration(seconds: MediaQuery.accessibleNavigationOf(context) ? 10 : 3),
    widget.onDone,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _start();
  }

  @override
  void dispose() {
    _close?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final (title, detail) = switch (widget.event) {
      GoalReached() => (
        l10n.goalReached,
        format.digits(l10n.daysInARow(ref.watch(daysInARowProvider))),
      ),
      SurahFinished(:final surah) => (
        l10n.surahFinished(widget.surahs[surah - 1].name(context)),
        format.digits(l10n.ayahCount(widget.surahs[surah - 1].ayahCount)),
      ),
      QuranFinished() => (l10n.quranFinished, l10n.quranFinishedDetail),
    };
    return GestureDetector(
      onTap: widget.onDone,
      child: ColoredBox(
        color: colors.surface.withValues(alpha: 0.88),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Semantics(
              liveRegion: true,
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: Motion.of(
                      context,
                      const Duration(milliseconds: 900),
                    ),
                    curve: Curves.easeOutBack,
                    builder: (_, value, child) => Transform.rotate(
                      angle: (1 - value) * pi / 4,
                      child: Transform.scale(scale: value, child: child),
                    ),
                    child: const StarBadge.icon(
                      Icons.check_outlined,
                      size: 132,
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.titleFont(theme.textTheme.headlineMedium),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    detail,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
