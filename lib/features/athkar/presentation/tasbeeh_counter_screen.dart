import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/athkar_providers.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_counter_page.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/athkar_text_settings.dart';
import 'package:ascend/features/settings/presentation/haptic_settings_view.dart';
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
                  itemBuilder: (_, index) => TasbeehCounterPage(
                    item: tasbeehList[index],
                    counts: counts,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _choose(TasbeehCounts counts) async {
    final index = await showSheet<int>(
      context,
      (_) => _DhikrList(index: _index, counts: counts),
    );
    if (index != null && mounted) _show(index);
  }

  Future<void> _showSettings() => showSheet(
    context,
    (_) => const SheetBody(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: [
          AthkarTextSettings(place: TextPlace.counter),
          Divider(),
          HapticSettingsView(),
        ],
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
    return SheetBody(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      child: Column(
        children: [
          for (final (i, item) in tasbeehList.indexed)
            ListTile(
              selected: i == index,
              selectedTileColor: colors.surfaceContainerHighest,
              shape: const RoundedRectangleBorder(borderRadius: Corners.inner),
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
    );
  }
}
