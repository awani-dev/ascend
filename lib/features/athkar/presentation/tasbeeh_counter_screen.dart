import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/athkar_providers.dart';
import 'package:ascend/features/athkar/presentation/count_button.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/settings/presentation/athkar_text_settings.dart';
import 'package:ascend/features/settings/presentation/haptic_settings_view.dart';
import 'package:ascend/features/settings/presentation/number_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One counter for each dhikr. Swipe, or tap a name at the top, to switch.
class TasbeehCounterScreen extends ConsumerStatefulWidget {
  const new({required this.id, super.key});

  /// The dhikr to start with.
  final String id;

  @override
  ConsumerState<TasbeehCounterScreen> createState() =>
      _TasbeehCounterScreenState();
}

class _TasbeehCounterScreenState extends ConsumerState<TasbeehCounterScreen> {
  late int _index = tasbeehList.indexWhere((t) => t.id == widget.id);
  late final _pages = PageController(initialPage: _index);

  @override
  void didUpdateWidget(TasbeehCounterScreen old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id) return;
    _index = tasbeehList.indexWhere((t) => t.id == widget.id);
    _pages.jumpToPage(_index);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _show(int index) {
    final duration = Motion.of(context, Motion.medium);
    // Sliding past the ones between would select each of them on the way.
    if (duration == Duration.zero || (index - _index).abs() > 1) {
      _pages.jumpToPage(index);
    } else {
      _pages.animateToPage(index, duration: duration, curve: Motion.curve);
    }
  }

  void _onShown(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    ref.read(tasbeehProvider.notifier).select(tasbeehList[index]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = tasbeehList[_index];
    final counts =
        ref.watch(tasbeehProvider).value ??
        TasbeehCounts(day: ref.watch(athkarDayProvider));
    return Scaffold(
      appBar: AlignedBar(
        AppBar(
          titleSpacing: 8,
          title: Tooltip(
            message: l10n.chooseDhikr,
            child: InkWell(
              borderRadius: Corners.field,
              onTap: () => unawaited(_choose(counts)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Space.xs,
                    children: [
                      Flexible(
                        child: Text(
                          tasbeehName(context, item),
                          overflow: TextOverflow.ellipsis,
                          style: titleStyle(
                            Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                      const Icon(Icons.expand_more_outlined),
                    ],
                  ),
                ),
              ),
            ),
          ),
          actions: [
            IconButton(
              tooltip: l10n.counterSettings,
              onPressed: () => unawaited(_showSettings()),
              icon: const Icon(Icons.tune_outlined),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: ReadableWidth(
          child: Column(
            children: [
              _Dots(index: _index),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: tasbeehList.length,
                  onPageChanged: _onShown,
                  itemBuilder: (_, index) =>
                      _CounterPage(item: tasbeehList[index], counts: counts),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _choose(TasbeehCounts counts) async {
    final index = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _DhikrList(index: _index, counts: counts),
    );
    if (index != null && mounted) _show(index);
  }

  Future<void> _showSettings() => showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          children: [HapticSettingsView(), Divider(), AthkarTextSettings()],
        ),
      ),
    ),
  );
}

/// Shows that there are more to the side.
class _Dots extends StatelessWidget {
  const new({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < tasbeehList.length; i++)
              AnimatedContainer(
                duration: Motion.of(context, Motion.medium),
                curve: Motion.curve,
                width: i == index ? 20 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: Corners.bar,
                  color: i == index ? colors.primary : colors.outlineVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Every dhikr by name. The star holds its number and fills once that was
/// reached today.
class _DhikrList extends ConsumerWidget {
  const new({required this.index, required this.counts});

  final int index;
  final TasbeehCounts counts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final colors = Theme.of(context).colorScheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          children: [
            for (final (i, item) in tasbeehList.indexed)
              ListTile(
                selected: i == index,
                selectedTileColor: colors.surfaceContainerHighest,
                shape: const RoundedRectangleBorder(
                  borderRadius: Corners.inner,
                ),
                leading: switch (counts.roundOf(item)) {
                  final round? => StarBadge(
                    format.digits(round),
                    filled: counts.of(item) >= round,
                  ),
                  null => const StarBadge.icon(
                    Icons.all_inclusive_outlined,
                    size: 44,
                  ),
                },
                title: Text(tasbeehName(context, item)),
                trailing: counts.of(item) == 0
                    ? null
                    : ValuePill(format.digits(counts.of(item))),
                onTap: () => Navigator.of(context).pop(i),
              ),
          ],
        ),
      ),
    );
  }
}

/// The words, with a low bar to count with under them. The rest of the page
/// counts too, so the thumb need not aim.
class _CounterPage extends ConsumerWidget {
  const new({required this.item, required this.counts});

  final Tasbeeh item;
  final TasbeehCounts counts;

  @override
  Widget build(BuildContext context, WidgetRef ref) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => ref.read(tasbeehProvider.notifier).tap(item),
    excludeFromSemantics: true,
    child: Column(
      children: [
        Expanded(
          child: _FadedEdge(
            child: LayoutBuilder(
              builder: (_, area) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0, area.maxHeight - 36),
                  ),
                  child: Center(
                    child: _Words(
                      item: item,
                      step: counts.progress(item).step,
                      round: counts.roundOf(item),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: _CounterDock(item: item, counts: counts),
        ),
      ],
    ),
  );
}

/// The number between undo and start again, over a line for the round and the
/// day's total.
class _CounterDock extends ConsumerStatefulWidget {
  const new({required this.item, required this.counts});

  final Tasbeeh item;
  final TasbeehCounts counts;

  @override
  ConsumerState<_CounterDock> createState() => _CounterDockState();
}

class _CounterDockState extends ConsumerState<_CounterDock> {
  /// The count before starting again. Undo brings it back until something new
  /// is counted. A message would cover the button to count with.
  int? _cleared;

  @override
  void didUpdateWidget(_CounterDock old) {
    super.didUpdateWidget(old);
    if (widget.item != old.item ||
        widget.counts.day != old.counts.day ||
        widget.counts.of(widget.item) > 0) {
      _cleared = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final _CounterDock(:item, :counts) = widget;
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final (:step, :shown, :target, fraction: _) = counts.progress(item);
    final phraseFractions = counts.phraseFractions(item);
    final count = counts.of(item);
    final round = counts.roundOf(item);
    final controller = ref.read(tasbeehProvider.notifier);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: _cleared == null ? l10n.undoCount : l10n.undo,
                  onPressed: switch (_cleared) {
                    final cleared? => () => controller.restore(item, cleared),
                    null when count == 0 => null,
                    null => () => controller.undo(item),
                  },
                  icon: const Icon(Icons.undo_outlined),
                ),
                Expanded(
                  child: CountButton(
                    label: step.arabic,
                    count: format.digits(shown),
                    target: target == null ? null : format.digits('/ $target'),
                    isDone:
                        phraseFractions.isNotEmpty &&
                        phraseFractions.every((f) => f >= 1),
                    onTap: () => controller.tap(item),
                  ),
                ),
                IconButton(
                  tooltip: l10n.startAgain,
                  onPressed: count == 0
                      ? null
                      : () {
                          setState(() => _cleared = count);
                          controller.reset(item);
                        },
                  icon: const Icon(Icons.restart_alt_outlined),
                ),
              ],
            ),
            if (phraseFractions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 2),
                child: CountBar(phraseFractions),
              ),
            const SizedBox(height: 6),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              children: [
                for (final text in [
                  l10n.todayCount('$count'),
                  if (round != null && count >= round)
                    l10n.roundsDone(count ~/ round),
                ])
                  Text(
                    format.digits(text),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontFeatures: tabularFigures,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Long words fade out at the bottom instead of being cut.
class _FadedEdge extends StatelessWidget {
  const new({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (bounds) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [Colors.black, Colors.black, Colors.transparent],
      stops: [0, math.max(0, 1 - 28 / math.max(bounds.height, 1)), 1],
    ).createShader(bounds),
    child: child,
  );
}

/// The dhikr in Arabic, how it sounds and what it means, then its source.
class _Words extends ConsumerWidget {
  const new({required this.item, required this.step, required this.round});

  final Tasbeeh item;
  final TasbeehStep step;
  final int? round;

  Future<void> _editGoal(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final controller = ref.read(tasbeehProvider.notifier);
    final goal = await askNumber(
      context,
      title: l10n.goal,
      value: round ?? 0,
      min: 0,
      max: 10000,
      suggestions: {
        0: l10n.noGoal,
        for (final goal in const [10, 20, 50, 100, 200, 500, 1000])
          goal: format.digits(goal),
      },
    );
    if (goal == null) return;
    controller.setGoal(item, goal == 0 ? null : goal);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = colors.onSurfaceVariant;
    final language = context.languageCode;
    final fontSize = ref.watch(
      settingsProvider.select((s) => s.appearance.athkarFontSize),
    );
    // Short words may stand large. Long ones keep the size the user chose.
    final isShort = step.arabic.length < 40;
    return Column(
      children: [
        FadeSwitcher(
          alignment: Alignment.topCenter,
          child: Column(
            key: ValueKey(step.arabic),
            children: [
              SizedBox(
                width: double.infinity,
                child: Text(
                  step.arabic,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: ref.arabicStyle(
                    step.arabic,
                    isShort ? fontSize * 1.5 : fontSize + 2,
                    height: isShort ? 1.7 : 1.9,
                    color: colors.onSurface,
                  ),
                ),
              ),
              if (language != 'ar') ...[
                const SizedBox(height: 4),
                Text(
                  step.latin,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  step.meaning.of(language),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          item.virtue.of(language),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: 4),
        Text(
          format.digits(item.source.of(language)),
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(color: muted),
        ),
        if (item.isAlsoMorning) ...[
          const SizedBox(height: 4),
          Text(
            l10n.sharedWithMorning,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
        if (item.narratedTotal == null) ...[
          const SizedBox(height: 12),
          ActionChip(
            avatar: const Icon(Icons.flag_outlined),
            label: Text(
              '${l10n.goal}: '
              '${round == null ? l10n.noGoal : format.digits(round!)}',
            ),
            onPressed: () => unawaited(_editGoal(context, ref)),
          ),
          Text(
            l10n.noNarratedCount,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ],
    );
  }
}
