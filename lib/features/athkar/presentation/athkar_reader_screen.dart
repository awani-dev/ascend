import 'dart:async';

import 'package:ascend/core/confirm.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/haptic_player.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/athkar_providers.dart';
import 'package:ascend/features/athkar/presentation/athkar_reader_dock.dart';
import 'package:ascend/features/athkar/presentation/dhikr_text.dart';
import 'package:ascend/features/settings/presentation/athkar_text_settings.dart';
import 'package:ascend/features/zad/presentation/challenge_providers.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
    if (AthkarCategory.isDaily(widget.categoryId) &&
        areAthkarSaid(items, counts)) {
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
    final session = ref.watch(athkarSessionKeyProvider(widget.categoryId));
    // A list left open goes back to its beginning with its counts. The next
    // one can be shorter.
    ref.listen(athkarSessionKeyProvider(widget.categoryId), (_, _) {
      _openedByCount = null;
      _index = 0;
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
    final done = items.where((d) => (progress[d.id] ?? 0) >= d.repeat).length;
    return Scaffold(
      appBar: _bar(context, session, done: done, total: items.length),
      body: ReadableWidth(
        child: pages == null
            ? Unread(
                hasFailed: loaded.hasError,
                onRetry: () => ref
                  ..invalidate(athkarItemsProvider(widget.categoryId))
                  ..invalidate(athkarCategoriesProvider),
              )
            : _reader(pages, session, items, progress),
      ),
    );
  }

  /// The name of the set, what else can be done with it, and how much of it is
  /// said.
  PreferredSizeWidget _bar(
    BuildContext context,
    String session, {
    required int done,
    required int total,
  }) {
    final l10n = context.l10n;
    final category = ref
        .watch(athkarCategoriesProvider)
        .value
        ?.where((c) => c.id == widget.categoryId)
        .firstOrNull;
    final isSaved =
        ref.watch(savedAthkarProvider).value?.contains(widget.categoryId) ??
        false;
    final height = 7 * ref.progressThickness;
    return pageBar(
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
        preferredSize: Size.fromHeight(height + 4),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: total == 0 ? 0 : done / total),
            duration: Motion.of(context, Motion.long),
            curve: Motion.curve,
            builder: (_, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: height,
              borderRadius: Corners.bar,
              semanticsLabel: l10n.progress,
            ),
          ),
        ),
      ),
    );
  }

  /// A page for each dhikr, over the buttons for the one in view.
  Widget _reader(
    PageController pages,
    String session,
    List<Dhikr> items,
    Map<int, int> progress,
  ) {
    // On its side a phone has more room beside the text than below it.
    final isLow = isLowWindow(context);
    void count() => _count(items[_index], session, _index, items);
    return LayoutBuilder(
      builder: (context, area) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: count,
        excludeFromSemantics: true,
        child: Flex(
          direction: isLow ? Axis.horizontal : Axis.vertical,
          children: [
            Expanded(
              child: PageView.builder(
                controller: pages,
                itemCount: items.length,
                onPageChanged: (index) => setState(() => _index = index),
                itemBuilder: (_, index) => DhikrText(dhikr: items[index]),
              ),
            ),
            ConstrainedBox(
              // Very large text must leave the dhikr its room.
              constraints: isLow
                  ? const BoxConstraints(maxWidth: 256)
                  : BoxConstraints(maxHeight: area.maxHeight * 0.6),
              child: AthkarReaderDock(
                dhikr: items[_index],
                count: progress[items[_index].id] ?? 0,
                position: ref
                    .formatter(context)
                    .digits('${_index + 1} / ${items.length}'),
                isUntouched: progress.values.every((c) => c == 0),
                onCount: count,
                onUndo: _undoable(session, items) == null
                    ? null
                    : () => _undo(session, items),
                onPrevious: _index == 0 ? null : () => _turnTo(_index - 1),
                onNext: _index == items.length - 1
                    ? null
                    : () => _turnTo(_index + 1),
                onDone: areAthkarSaid(items, progress) ? _close : null,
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
    _openedByCount = null;
    await ref.read(athkarProgressProvider(session).notifier).reset();
    if (_pages case final pages? when pages.hasClients) pages.jumpToPage(0);
  }

  Future<void> _showTextSize(BuildContext context) => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => const SheetBody(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: AthkarTextSettings(),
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
