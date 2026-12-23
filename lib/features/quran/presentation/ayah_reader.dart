import 'dart:async';
import 'dart:math';

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading_progress.dart';
import 'package:ascend/features/quran/presentation/quran_actions.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reader_bar.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One verse fills the page, and a swipe brings the next. A verse that stays
/// in view for a moment counts as read.
class AyahReader extends ConsumerStatefulWidget {
  const new({
    required this.start,
    required this.surahs,
    required this.segments,
    required this.quarters,
    required this.onMoved,
    super.key,
  });

  final AyahRef start;
  final List<Surah> surahs;
  final List<QuranSegment> segments;
  final List<QuranDivision> quarters;
  final ValueChanged<AyahRef> onMoved;

  @override
  ConsumerState<AyahReader> createState() => _AyahReaderState();
}

class _AyahReaderState extends ConsumerState<AyahReader> {
  /// Verses before each surah.
  late final List<int> _before = () {
    var sum = 0;
    return [
      for (final surah in widget.surahs)
        (sum += surah.ayahCount) - surah.ayahCount,
    ];
  }();
  late int _index = _indexOf(widget.start);
  late final _pages = PageController(initialPage: _index);
  bool _showsBar = true;
  Timer? _dwell;

  /// The verse [_dwell] is waiting for.
  AyahRef? _waiting;
  final List<ReadingEvent> _events = [];

  int get _total => _before.last + widget.surahs.last.ayahCount;

  int _indexOf(AyahRef ref) => _before[ref.surah - 1] + ref.ayah - 1;

  AyahRef _refAt(int index) {
    var surah = widget.surahs.length;
    while (_before[surah - 1] > index) {
      surah--;
    }
    return (surah: surah, ayah: index - _before[surah - 1] + 1);
  }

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
    widget.onMoved(_refAt(index));
  }

  /// Starts the clock once the text of the current verse is on screen.
  void _onShown(Ayah ayah) {
    if (ayah.ref != _refAt(_index) || _waiting == ayah.ref) return;
    _waiting = ayah.ref;
    _dwell?.cancel();
    _dwell = Timer(timeToRead(ayah.text), () => unawaited(_count(ayah.ref)));
  }

  Future<void> _count(AyahRef at) async {
    final before = await ref.read(readingProvider.future);
    if (!mounted || (before.today.contains(at) && before.read.contains(at))) {
      return;
    }
    final events = await ref.read(readingProvider.notifier).markRead([at]);
    if (!mounted) return;
    ref
        .read(hapticsProvider)
        .play(events.isEmpty ? HapticCue.count : HapticCue.complete);
    if (events.isNotEmpty) setState(() => _events.addAll(events));
  }

  void _turn(int by) {
    final to = _index + by;
    if (to < 0 || to >= _total) return;
    final duration = Motion.of(context, Motion.medium);
    duration == Duration.zero
        ? _pages.jumpToPage(to)
        : _pages.animateToPage(to, duration: duration, curve: Motion.curve);
  }

  void _jumpTo(AyahRef to) => _pages.jumpToPage(_indexOf(to));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final at = _refAt(_index);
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
                itemCount: _total,
                onPageChanged: _onPage,
                itemBuilder: (_, index) {
                  final ref = _refAt(index);
                  return _Settle(
                    controller: _pages,
                    index: index,
                    initial: _index,
                    child: _AyahPage(
                      at: ref,
                      segment:
                          widget.segments[widget.segments.indexOfAyah(ref)],
                      surah: widget.surahs[ref.surah - 1],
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
              title: widget.surahs[at.surah - 1].name(context),
              subtitle: format.digits(
                [
                  l10n.pageNumber(page),
                  if (widget.quarters.isNotEmpty)
                    l10n.juzNumber(widget.quarters.juzOf(at)),
                ].join(' · '),
              ),
              progress: (_index + 1) / _total,
              at: () => _refAt(_index),
              onGoTo: _jumpTo,
            ),
            const Positioned(left: 0, right: 0, bottom: 0, child: _Footer()),
            BackToTopButton(
              visible: at.ayah > 1,
              tooltip: l10n.backToSurahStart,
              // Above the goal.
              bottom: 72,
              onPressed: () {
                _jumpTo((surah: at.surah, ayah: 1));
                offerReturn(context, ref, widget.surahs, at, _jumpTo);
              },
            ),
            if (_events.isNotEmpty)
              Positioned.fill(
                child: _Celebration(
                  key: ObjectKey(_events.first),
                  event: _events.first,
                  surahs: widget.surahs,
                  onDone: () => setState(() => _events.removeAt(0)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Verses fade and grow into place as they are swiped.
class _Settle extends StatelessWidget {
  const new({
    required this.controller,
    required this.index,
    required this.initial,
    required this.child,
  });

  final PageController controller;
  final int index;
  final int initial;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedBuilder(
          animation: controller,
          child: child,
          builder: (_, child) {
            final page =
                controller.hasClients &&
                    controller.position.hasContentDimensions
                ? controller.page!
                : initial.toDouble();
            final away = min((page - index).abs(), 1);
            return Opacity(
              opacity: 1 - 0.75 * away,
              child: Transform.scale(scale: 1 - 0.08 * away, child: child),
            );
          },
        );
}

class _AyahPage extends ConsumerStatefulWidget {
  const new({
    required this.at,
    required this.segment,
    required this.surah,
    required this.isCurrent,
    required this.onShown,
    required this.onTurn,
  });

  final AyahRef at;
  final QuranSegment segment;
  final Surah surah;
  final bool isCurrent;
  final ValueChanged<Ayah> onShown;
  final ValueChanged<int> onTurn;

  @override
  ConsumerState<_AyahPage> createState() => _AyahPageState();
}

class _AyahPageState extends ConsumerState<_AyahPage> {
  /// How far past its end a long verse must be pulled to turn the page.
  static const _pull = 48.0;
  double _pulled = 0;
  bool _hasMore = false;

  bool _onScroll(Notification notification) {
    if (notification is ScrollStartNotification) _pulled = 0;
    if (notification
        case OverscrollNotification(:final overscroll, :final dragDetails?)
        when dragDetails.primaryDelta != 0) {
      final before = _pulled;
      _pulled += overscroll;
      if (before.abs() < _pull && _pulled.abs() >= _pull) {
        widget.onTurn(_pulled > 0 ? 1 : -1);
      }
    }
    final metrics = switch (notification) {
      ScrollMetricsNotification(:final metrics) => metrics,
      ScrollUpdateNotification(:final metrics) => metrics,
      _ => null,
    };
    if (metrics != null && (metrics.extentAfter > 8) != _hasMore) {
      // Metrics may arrive while the page is being laid out.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _hasMore = metrics.extentAfter > 8);
      });
    }
    // The page view must not mistake it for its own.
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final size = ref.watch(settingsProvider.select((s) => s.quran.fontSize));
    final ayah = ref
        .watch(segmentAyahsProvider(widget.segment))
        .value
        ?.where((a) => a.ref == widget.at)
        .firstOrNull;
    if (ayah == null) return const SizedBox.expand();
    if (widget.isCurrent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onShown(ayah);
      });
    }
    final isRead = ref.watch(
      readingProvider.select(
        (p) => p.value?.today.contains(widget.at) ?? false,
      ),
    );
    final style = ref.quranStyle(size, height: 2.1, color: colors.onSurface);
    final (:basmala, :body) = ayah.layoutParts;
    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => NotificationListener<Notification>(
            onNotification: _onScroll,
            child: SingleChildScrollView(
              // Only a verse longer than the page scrolls by itself.
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                24,
                readerBarHeight(context),
                24,
                104,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: max(
                    0,
                    constraints.maxHeight - readerBarHeight(context) - 104,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Semantics(
                      label: format.digits(
                        '${widget.surah.name(context)} ${widget.at.ayah}',
                      ),
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StarBadge(
                            format.digits(widget.at.ayah),
                            filled: isRead,
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              widget.surah.name(context),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (basmala != null)
                      Text(
                        basmala,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: style.copyWith(color: colors.primary),
                      ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: body),
                          TextSpan(
                            text: ' ${ayahMarker(widget.at.ayah)}',
                            style: TextStyle(
                              // Other fonts may put the number beside the sign.
                              fontFamily: QuranFont.amiriQuran.family,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      style: style,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                    ),
                    const SizedBox(height: 20),
                    AyahActions(ayah: ayah, surah: widget.surah),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_hasMore)
          Positioned(
            left: 0,
            right: 0,
            bottom: 72,
            child: IgnorePointer(
              child: Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: colors.surfaceContainerHigh,
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down_outlined,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Today's verses towards the goal, and the streak.
class _Footer extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(settingsProvider.select((s) => s.quran.dailyGoal));
    final progress = ref.watch(readingProvider).value;
    if (goal == 0 || progress == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final streak = progress.streak(ref.watch(todayProvider));
    final style = theme.textTheme.labelLarge?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return ColoredBox(
      color: colors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(end: min(progress.today.length / goal, 1)),
                duration: Motion.of(context, Motion.long),
                curve: Motion.curve,
                builder: (_, value, _) => ExcludeSemantics(
                  child: LinearProgressIndicator(
                    value: value,
                    minHeight: 6 * ref.progressThickness,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.versesToday(
                        format.digits(progress.today.length),
                        format.digits(goal),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                  if (streak > 0)
                    Semantics(
                      label: format.digits(l10n.daysInARow(streak)),
                      excludeSemantics: true,
                      child: Row(
                        children: [
                          Icon(
                            Icons.local_fire_department_outlined,
                            size: 20,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(format.digits(streak), style: style),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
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
      GoalReached(:final streak) => (
        l10n.goalReached,
        format.digits(l10n.daysInARow(streak)),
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
