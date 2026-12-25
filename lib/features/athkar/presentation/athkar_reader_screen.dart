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
  int count(Dhikr dhikr) {
    final current = state.value ?? const {};
    final next = ((current[dhikr.id] ?? 0) + 1).clamp(0, dhikr.repeat);
    state = AsyncData({...current, dhikr.id: next});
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
    if (AthkarCategory.isDaily(widget.categoryId) &&
        items.every((d) => (counts[d.id] ?? 0) >= d.repeat)) {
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
    final pages = _pages;
    if (finished && index < total - 1 && pages != null) {
      final duration = Motion.of(context, Motion.medium);
      if (duration == Duration.zero) {
        pages.jumpToPage(index + 1);
      } else {
        pages.nextPage(duration: duration, curve: Motion.curve);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final session = ref.watch(athkarSessionKeyProvider(widget.categoryId));
    // A list left open overnight goes back to its beginning with its counts.
    ref.listen(athkarSessionKeyProvider(widget.categoryId), (_, _) {
      if (_pages case final pages? when pages.hasClients) pages.jumpToPage(0);
    });
    final loaded = ref.watch(athkarItemsProvider(widget.categoryId));
    final items = loaded.value ?? const [];
    final saved = ref.watch(athkarProgressProvider(session));
    final progress = saved.value ?? const {};
    if (items.isNotEmpty && (saved.hasValue || saved.hasError)) {
      _pages ??= PageController(initialPage: firstUnfinished(items, progress));
    }
    final pages = _pages;
    final category = ref
        .watch(athkarCategoriesProvider)
        .value
        ?.where((c) => c.id == widget.categoryId)
        .firstOrNull;
    final done = items.where((d) => (progress[d.id] ?? 0) >= d.repeat).length;
    final allDone = items.isNotEmpty && done == items.length;
    final barHeight = 7 * ref.progressThickness;
    final isSaved =
        ref.watch(savedAthkarProvider).value?.contains(widget.categoryId) ??
        false;
    return Scaffold(
      appBar: AppBar(
        title: Text(category?.title(context) ?? ''),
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
        child: Column(
          children: [
            FadeSwitcher(
              alignment: Alignment.center,
              child: !allDone
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      key: const ValueKey('done'),
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        l10n.sessionDone,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
            ),
            Expanded(
              child: pages == null
                  ? Unread(
                      hasFailed: loaded.hasError,
                      onRetry: () => ref
                        ..invalidate(athkarItemsProvider(widget.categoryId))
                        ..invalidate(athkarCategoriesProvider),
                    )
                  : PageView.builder(
                      controller: pages,
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final dhikr = items[index];
                        return _DhikrPage(
                          dhikr: dhikr,
                          count: progress[dhikr.id] ?? 0,
                          position: format.digits(
                            '${index + 1} / ${items.length}',
                          ),
                          onCount: () => _count(dhikr, session, index, items),
                        );
                      },
                    ),
            ),
          ],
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

class _DhikrPage extends ConsumerWidget {
  const new({
    required this.dhikr,
    required this.count,
    required this.position,
    required this.onCount,
  });

  final Dhikr dhikr;
  final int count;
  final String position;
  final VoidCallback onCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final isArabic = context.languageCode == 'ar';
    final size = ref.watch(
      settingsProvider.select((s) => s.appearance.athkarFontSize),
    );
    final virtue = isArabic ? dhikr.virtue : dhikr.virtueEnglish;
    final source = isArabic
        ? dhikr.source
        : dhikr.sourceEnglish ?? dhikr.source;
    final finished = count >= dhikr.repeat;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onCount,
      excludeFromSemantics: true,
      child: Flex(
        // On its side a phone has more room beside the text than below it.
        direction: MediaQuery.sizeOf(context).height < 480
            ? Axis.horizontal
            : Axis.vertical,
        children: [
          Expanded(
            child: BackToTop(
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
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    button: true,
                    label: context.l10n.countRepetition,
                    value: format.digits('$count / ${dhikr.repeat}'),
                    onTap: finished ? null : onCount,
                    excludeSemantics: true,
                    child: SizedBox.square(
                      dimension: 96,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          TweenAnimationBuilder<double>(
                            tween: Tween(end: count / dhikr.repeat),
                            duration: Motion.of(context, Motion.short),
                            curve: Motion.curve,
                            builder: (_, value, _) => CircularProgressIndicator(
                              value: value,
                              strokeWidth: 10 * ref.progressThickness,
                              strokeCap: StrokeCap.round,
                              backgroundColor:
                                  theme.colorScheme.surfaceContainerHighest,
                            ),
                          ),
                          Center(
                            child: AnimatedSwitcher(
                              duration: Motion.of(context, Motion.short),
                              transitionBuilder: (child, animation) =>
                                  ScaleTransition(
                                    scale: animation,
                                    child: child,
                                  ),
                              child: finished
                                  ? Icon(
                                      Icons.check_outlined,
                                      size: 40,
                                      color: theme.colorScheme.primary,
                                    )
                                  : Text(
                                      format.digits(dhikr.repeat - count),
                                      style: theme.textTheme.headlineMedium,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ValuePill(position),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
