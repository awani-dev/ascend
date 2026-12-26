import 'dart:async';
import 'dart:math';

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/badges.dart';
import 'package:ascend/core/confirm.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/presentation/athkar_screen.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/settings/presentation/athkar_text_settings.dart';
import 'package:ascend/features/zad/presentation/challenge_providers.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final athkarItemsProvider = FutureProvider.autoDispose
    .family<List<Dhikr>, String>(
      (ref, id) => ref.watch(servicesProvider).athkar.items(id),
    );

/// Key of the running session. It changes when the daily reset is due.
final athkarSessionKeyProvider = Provider.autoDispose.family<String, String>((
  ref,
  categoryId,
) {
  final schedule = ref.watch(prayerScheduleProvider);
  if (schedule == null) return '$categoryId|${ref.watch(todayProvider)}';
  return const AthkarWindows().sessionKey(
    categoryId,
    schedule,
    ref.watch(settingsProvider.select((s) => s.athkar)),
    ref.watch(nowProvider),
  );
});

/// Whether every dhikr of a set was said today. Never for sets whose counts
/// are kept, because they would stay said for good.
final isAthkarSaidProvider = Provider.autoDispose.family<bool, String>((
  ref,
  categoryId,
) {
  if (!ref.watch(settingsProvider.select((s) => s.athkar.dailyReset))) {
    return false;
  }
  final items = ref.watch(athkarItemsProvider(categoryId)).value;
  final session = ref.watch(athkarSessionKeyProvider(categoryId));
  final counts = ref.watch(athkarProgressProvider(session)).value;
  return items != null && counts != null && _areSaid(items, counts);
});

/// The athkar whose time it is, until they are said.
final dueAthkarProvider = Provider.autoDispose<AthkarWindow?>((ref) {
  final active = ref.watch(activeAthkarProvider);
  if (active == null) return null;
  return ref.watch(isAthkarSaidProvider(active.period.categoryId))
      ? null
      : active;
});

bool _areSaid(List<Dhikr> items, Map<int, int> counts) =>
    items.isNotEmpty && items.every((d) => (counts[d.id] ?? 0) >= d.repeat);

final athkarProgressProvider = AsyncNotifierProvider.autoDispose
    .family<AthkarProgressController, Map<int, int>, String>(
      AthkarProgressController.new,
    );

final class AthkarProgressController extends AsyncNotifier<Map<int, int>> {
  new(this.sessionKey);
  final String sessionKey;

  /// Counters that hold the count of a dhikr of this set, by its id.
  Map<int, Tasbeeh> _shared = const {};

  AthkarRepository get _repository => ref.read(servicesProvider).athkar;

  @override
  Future<Map<int, int>> build() async {
    // Counters begin anew each day. A set that never does cannot share theirs.
    final [category, day] = sessionKey.split('|');
    final shares = category == AthkarCategory.morningId && day != 'always';
    final items = shares
        ? ref.watch(athkarItemsProvider(category).future)
        : null;
    final counting = shares ? ref.watch(tasbeehProvider.future) : null;
    final own = await _repository.progress(sessionKey);
    final shared = sharedCounters(await items ?? const []);
    final counts = await counting;
    _shared = shared;
    return {
      ...own,
      if (counts != null)
        for (final MapEntry(key: id, value: item) in shared.entries)
          id: min(item.narratedTotal!, max(own[id] ?? 0, counts.of(item))),
    };
  }

  /// Counts one repetition. Returns the new count.
  int count(Dhikr dhikr) => _set(dhikr, _countOf(dhikr) + 1);

  /// Whether there is a repetition to take back. A counter that went on past
  /// this set would lose what was counted there.
  bool canUndo(Dhikr dhikr) {
    if (_countOf(dhikr) == 0) return false;
    final item = _shared[dhikr.id];
    final counts = ref.read(tasbeehProvider).value;
    return item == null || counts == null || counts.of(item) <= dhikr.repeat;
  }

  void undo(Dhikr dhikr) => _set(dhikr, _countOf(dhikr) - 1);

  int _countOf(Dhikr dhikr) => state.value?[dhikr.id] ?? 0;

  int _set(Dhikr dhikr, int count) {
    final next = count.clamp(0, dhikr.repeat);
    state = AsyncData({...?state.value, dhikr.id: next});
    if (_shared[dhikr.id] case final item?) {
      ref.read(tasbeehProvider.notifier).share(item, next);
    } else {
      unawaited(_repository.saveProgress(sessionKey, dhikr.id, next));
    }
    return next;
  }

  Future<void> reset() async {
    await _repository.clearProgress(sessionKey);
    for (final item in _shared.values) {
      ref.read(tasbeehProvider.notifier).share(item, 0);
    }
    state = const AsyncData({});
  }
}

class AthkarReaderScreen extends ConsumerStatefulWidget {
  const new({required this.categoryId, super.key});
  final String categoryId;

  @override
  ConsumerState<AthkarReaderScreen> createState() => _AthkarReaderScreenState();
}

class _AthkarReaderScreenState extends ConsumerState<AthkarReaderScreen> {
  /// Made once it is known where to start.
  PageController? _pages;
  int _index = 0;

  /// The page that opened by itself because the one before it was finished.
  /// There the last tap can still be taken back.
  int? _openedByCount;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  void _count(Dhikr dhikr, String session, int index, List<Dhikr> items) {
    final total = items.length;
    final progress = ref.read(athkarProgressProvider(session));
    if ((progress.value?[dhikr.id] ?? 0) >= dhikr.repeat) return;
    final count = ref
        .read(athkarProgressProvider(session).notifier)
        .count(dhikr);
    final finished = count >= dhikr.repeat;
    final counts = ref.read(athkarProgressProvider(session)).value ?? const {};
    if (AthkarCategory.isDaily(widget.categoryId) && _areSaid(items, counts)) {
      unawaited(ref.read(zadDaysProvider.notifier).finishDhikr());
      if (widget.categoryId == AthkarCategory.morningId) {
        unawaited(ref.read(challengeProvider.notifier).markMorning());
      }
    }
    // The last dhikr of the session ends it, like a round.
    ref
        .read(hapticsProvider)
        .play(
          !finished
              ? HapticCue.count
              : index == total - 1
              ? HapticCue.complete
              : HapticCue.milestone,
        );
    if (finished && index < total - 1) {
      _openedByCount = index + 1;
      _turnTo(index + 1);
    }
  }

  void _turnTo(int index) {
    final pages = _pages;
    if (pages == null || !pages.hasClients) return;
    final duration = Motion.of(context, Motion.medium);
    if (duration == Duration.zero) {
      pages.jumpToPage(index);
    } else {
      pages.animateToPage(index, duration: duration, curve: Motion.curve);
    }
  }

  /// Which dhikr undo would take one from: the one in view, or the one before
  /// it when its last repetition turned the page.
  int? _undoable(String session, List<Dhikr> items) {
    final progress = ref.read(athkarProgressProvider(session).notifier);
    if (progress.canUndo(items[_index])) return _index;
    if (_openedByCount == _index && progress.canUndo(items[_index - 1])) {
      return _index - 1;
    }
    return null;
  }

  void _undo(String session, List<Dhikr> items) {
    final index = _undoable(session, items);
    if (index == null) return;
    ref.read(hapticsProvider).play(HapticCue.change);
    ref.read(athkarProgressProvider(session).notifier).undo(items[index]);
    if (index != _index) _turnTo(index);
  }

  void _close() =>
      context.canPop() ? context.pop() : GoRouter.of(context).go('/athkar');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final session = ref.watch(athkarSessionKeyProvider(widget.categoryId));
    // A list left open overnight goes back to its beginning with its counts.
    ref.listen(athkarSessionKeyProvider(widget.categoryId), (_, _) {
      _openedByCount = null;
      if (_pages case final pages? when pages.hasClients) pages.jumpToPage(0);
    });
    final loaded = ref.watch(athkarItemsProvider(widget.categoryId));
    final items = loaded.value ?? const [];
    final saved = ref.watch(athkarProgressProvider(session));
    final progress = saved.value ?? const {};
    if (items.isNotEmpty && (saved.hasValue || saved.hasError)) {
      _pages ??= PageController(
        initialPage: _index = firstUnfinished(items, progress),
      );
    }
    final pages = _pages;
    final category = ref
        .watch(athkarCategoriesProvider)
        .value
        ?.where((c) => c.id == widget.categoryId)
        .firstOrNull;
    final done = items.where((d) => (progress[d.id] ?? 0) >= d.repeat).length;
    final allDone = items.isNotEmpty && done == items.length;
    // On its side a phone has more room beside the text than below it.
    final isLow = isLowWindow(context);
    final barHeight = 7 * ref.progressThickness;
    final isSaved =
        ref.watch(savedAthkarProvider).value?.contains(widget.categoryId) ??
        false;
    return Scaffold(
      appBar: pageBar(
        context,
        title: category?.title(context) ?? '',
        actions: [
          IconButton(
            tooltip: isSaved ? l10n.unsaveAthkar : l10n.saveAthkar,
            isSelected: isSaved,
            onPressed: () => unawaited(
              ref.read(savedAthkarProvider.notifier).toggle(widget.categoryId),
            ),
            icon: const Icon(Icons.bookmark_add_outlined),
            selectedIcon: const Icon(Icons.bookmark_added_outlined),
          ),
          PopupMenuButton<VoidCallback>(
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => unawaited(_showTextSize(context)),
                child: _MenuRow(Icons.format_size_outlined, l10n.textSize),
              ),
              PopupMenuItem(
                value: () => unawaited(_startAgain(session)),
                child: _MenuRow(Icons.restart_alt_outlined, l10n.startAgain),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(barHeight + 4),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: items.isEmpty ? 0 : done / items.length),
              duration: Motion.of(context, Motion.long),
              curve: Motion.curve,
              builder: (_, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: barHeight,
                borderRadius: Corners.bar,
                semanticsLabel: l10n.progress,
              ),
            ),
          ),
        ),
      ),
      body: ReadableWidth(
        child: pages == null
            ? Unread(
                hasFailed: loaded.hasError,
                onRetry: () => ref
                  ..invalidate(athkarItemsProvider(widget.categoryId))
                  ..invalidate(athkarCategoriesProvider),
              )
            : LayoutBuilder(
                builder: (context, area) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _count(items[_index], session, _index, items),
                  excludeFromSemantics: true,
                  child: Flex(
                    direction: isLow ? Axis.horizontal : Axis.vertical,
                    children: [
                      Expanded(
                        child: PageView.builder(
                          controller: pages,
                          itemCount: items.length,
                          onPageChanged: (index) =>
                              setState(() => _index = index),
                          itemBuilder: (_, index) =>
                              _DhikrText(dhikr: items[index]),
                        ),
                      ),
                      ConstrainedBox(
                        // Very large text must leave the dhikr its room.
                        constraints: isLow
                            ? const BoxConstraints(maxWidth: 256)
                            : BoxConstraints(maxHeight: area.maxHeight * 0.6),
                        child: _ReaderDock(
                          dhikr: items[_index],
                          count: progress[items[_index].id] ?? 0,
                          position: format.digits(
                            '${_index + 1} / ${items.length}',
                          ),
                          isUntouched: progress.values.every((c) => c == 0),
                          onCount: () =>
                              _count(items[_index], session, _index, items),
                          onUndo: _undoable(session, items) == null
                              ? null
                              : () => _undo(session, items),
                          onPrevious: _index == 0
                              ? null
                              : () => _turnTo(_index - 1),
                          onNext: _index == items.length - 1
                              ? null
                              : () => _turnTo(_index + 1),
                          onDone: allDone ? _close : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Future<void> _startAgain(String session) async {
    final counts = ref.read(athkarProgressProvider(session)).value ?? const {};
    if (counts.values.any((count) => count > 0)) {
      final confirmed = await confirm(
        context,
        action: context.l10n.startAgain,
        text: context.l10n.startAgainHint,
      );
      if (!confirmed || !mounted) return;
    }
    ref.read(hapticsProvider).play(HapticCue.change);
    _openedByCount = null;
    await ref.read(athkarProgressProvider(session).notifier).reset();
    if (_pages case final pages? when pages.hasClients) pages.jumpToPage(0);
  }

  Future<void> _showTextSize(BuildContext context) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: AthkarTextSettings(),
      ),
    ),
  );
}

class _MenuRow extends StatelessWidget {
  const new(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Icon(icon),
      Flexible(child: Text(text)),
    ],
  );
}

/// The words of one dhikr, what they mean and where they are from.
class _DhikrText extends ConsumerWidget {
  const new({required this.dhikr});
  final Dhikr dhikr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isArabic = context.languageCode == 'ar';
    final size = ref.watch(
      settingsProvider.select((s) => s.appearance.athkarFontSize),
    );
    final virtue = isArabic ? dhikr.virtue : dhikr.virtueEnglish;
    final source = isArabic
        ? dhikr.source
        : dhikr.sourceEnglish ?? dhikr.source;
    return BackToTop(
      after: 200,
      child: ListView(
        // Below the text there is room for the arrow.
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 72),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Text(
                dhikr.arabic,
                textDirection: TextDirection.rtl,
                style: ref.arabicStyle(
                  dhikr.arabic,
                  size,
                  height: 1.95,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          if (!isArabic && dhikr.translation != null) ...[
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                dhikr.translation!,
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ],
          if (virtue != null && virtue.isNotEmpty) ...[
            const SizedBox(height: 16),
            Card(
              color: theme.colorScheme.secondaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outlined,
                      size: 20,
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        virtue,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  source,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                tooltip: context.l10n.share,
                // The text as published, with its source.
                onPressed: () => unawaited(
                  shareText(
                    [
                      dhikr.arabic,
                      if (!isArabic) ?dhikr.translation,
                      source,
                    ].join('\n\n'),
                  ),
                ),
                icon: const Icon(Icons.share_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What to do with the dhikr in view: count it, take one back, turn the page.
/// It stays in place while the pages turn, so a finger, a key or a screen
/// reader can go on from one dhikr to the next.
class _ReaderDock extends ConsumerWidget {
  const new({
    required this.dhikr,
    required this.count,
    required this.position,
    required this.isUntouched,
    required this.onCount,
    required this.onUndo,
    required this.onPrevious,
    required this.onNext,
    required this.onDone,
  });

  final Dhikr dhikr;
  final int count;
  final String position;

  /// Whether nothing of the set was counted yet.
  final bool isUntouched;
  final VoidCallback onCount;
  final VoidCallback? onUndo;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Leaves the page, once every dhikr is said.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final pages = MaterialLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Above the number, where the next tap of a quick finger does not
            // land on it.
            FadeSwitcher(
              alignment: Alignment.bottomCenter,
              child: switch (onDone) {
                final onDone? => Padding(
                  key: const ValueKey('done'),
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          l10n.sessionDone,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: ButtonSize.main,
                        ),
                        onPressed: onDone,
                        child: Text(l10n.done),
                      ),
                    ],
                  ),
                ),
                null when isUntouched => Padding(
                  key: const ValueKey('hint'),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    l10n.countAnywhere,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                null => const SizedBox(width: double.infinity),
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 16,
              children: [
                _DockButton(
                  icon: Icons.undo_outlined,
                  tooltip: l10n.undoCount,
                  onPressed: onUndo,
                ),
                _CountRing(count: count, total: dhikr.repeat, onTap: onCount),
                // Keeps the number in the middle.
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 4,
              children: [
                _DockButton(
                  icon: Icons.chevron_left_outlined,
                  tooltip: pages.previousPageTooltip,
                  onPressed: onPrevious,
                ),
                Flexible(child: ValuePill(position)),
                _DockButton(
                  icon: Icons.chevron_right_outlined,
                  tooltip: pages.nextPageTooltip,
                  onPressed: onNext,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A button among what can be tapped to count. While it is switched off a tap
/// on it does nothing, rather than counting.
class _DockButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () {},
    excludeFromSemantics: true,
    child: IconButton(tooltip: tooltip, onPressed: onPressed, icon: Icon(icon)),
  );
}

/// How many repetitions are left, in a ring that fills up.
class _CountRing extends ConsumerWidget {
  const new({required this.count, required this.total, required this.onTap});

  final int count;
  final int total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final finished = count >= total;
    return Semantics(
      button: true,
      label: context.l10n.countRepetition,
      value: format.digits('$count / $total'),
      onTap: finished ? null : onTap,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 96,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: count / total),
                  duration: Motion.of(context, Motion.short),
                  curve: Motion.curve,
                  builder: (_, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 10 * ref.progressThickness,
                    strokeCap: StrokeCap.round,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
                Center(
                  child: AnimatedSwitcher(
                    duration: Motion.of(context, Motion.short),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: finished
                        ? Icon(
                            Icons.check_outlined,
                            size: 40,
                            color: theme.colorScheme.primary,
                          )
                        : Text(
                            format.digits(total - count),
                            style: theme.textTheme.headlineMedium,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
