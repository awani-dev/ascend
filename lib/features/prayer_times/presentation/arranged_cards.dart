import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_card.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/hijri/presentation/hijri_date_card.dart';
import 'package:ascend/features/prayer_times/domain/home_layout.dart';
import 'package:ascend/features/prayer_times/presentation/glide.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/upcoming_times.dart';
import 'package:ascend/features/quran/presentation/continue_button.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/memorize_tile.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the cards of home are being arranged.
final isArrangingHomeProvider = NotifierProvider<ArrangingHome, bool>(
  ArrangingHome.new,
);

final class ArrangingHome extends Notifier<bool> {
  @override
  bool build() => false;

  void start() => state = true;
  void stop() => state = false;
}

/// The cards of home in the order of the user. Holding one lifts it, and from
/// then on all of them can be moved, hidden and resized until "Done".
class ArrangedCards extends ConsumerStatefulWidget {
  const new({required this.hasTimes, super.key});

  /// Without a place there are no prayer times to show.
  final bool hasTimes;

  @override
  ConsumerState<ArrangedCards> createState() => _ArrangedCardsState();
}

class _ArrangedCardsState extends ConsumerState<ArrangedCards> {
  /// Shorter than the time after which a tooltip shows, which would win
  /// otherwise.
  static const _hold = Duration(milliseconds: 400);
  static const _holdAgain = Duration(milliseconds: 200);

  /// How close to the edge of the screen a lifted card scrolls the page.
  static const _scrollEdge = 120.0;

  /// A card keeps its state, and stays in the hand, when it changes its row.
  final _keys = {for (final card in HomeCard.values) card: GlobalKey()};

  /// The size of the lifted card when it was lifted.
  var _lifted = Size.zero;
  EdgeDraggingAutoScroller? _scroller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scroller = EdgeDraggingAutoScroller(
      Scrollable.of(context),
      velocityScalar: 20,
    );
  }

  @override
  void dispose() {
    _scroller?.stopAutoScroll();
    super.dispose();
  }

  void _change(HomeLayout Function(HomeLayout layout) edit) =>
      ref.change((s) => s.copyWith(home: edit(s.home)));

  void _setShown(HomeCard card, {required bool isShown}) {
    if (card == HomeCard.memorize) {
      ref.change((s) => s.copyWith(zad: s.zad.copyWith(isOnHome: isShown)));
      return;
    }
    _change((home) => home.withHidden(card, isHidden: !isShown));
    // Without a fast today the card has nothing to show unless it asks.
    if (card == HomeCard.fasting && isShown && !_hasFasting) {
      ref.change(
        (s) => s.copyWith(fasting: s.fasting.copyWith(askOnHome: true)),
      );
    }
  }

  bool get _hasFasting =>
      ref.read(fastingStatusProvider) != FastingStatus.hidden;

  void _move(HomeCard card, HomeCard target) {
    unawaited(HapticFeedback.selectionClick());
    _change((home) => home.move(card, target));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isArranging = ref.watch(isArrangingHomeProvider);
    final layout = ref.watch(settingsProvider.select((s) => s.home));
    final hasMemorize = ref.watch(hasMemorizeTileProvider);
    final hasFasting = ref.watch(
      fastingStatusProvider.select((status) => status != FastingStatus.hidden),
    );
    final isZadShown = ref.watch(settingsProvider.select((s) => s.zad.isShown));

    final shown = <HomeCard>[];
    final hidden = <HomeCard>[];
    for (final card in layout.order) {
      final needsTimes = card == HomeCard.times || card == HomeCard.fasting;
      if (needsTimes && !widget.hasTimes) continue;
      if (card == HomeCard.memorize && !isZadShown) continue;
      final isShown = card == HomeCard.memorize
          ? hasMemorize
          : !layout.hidden.contains(card) &&
                (card != HomeCard.fasting || hasFasting);
      (isShown ? shown : hidden).add(card);
    }

    // Two narrow cards in a row stand beside each other.
    final rows = <List<HomeCard>>[];
    for (final card in shown) {
      final isNarrow = layout.narrow.contains(card);
      if (isNarrow &&
          rows.isNotEmpty &&
          rows.last.length == 1 &&
          layout.narrow.contains(rows.last.single)) {
        rows.last.add(card);
      } else {
        rows.add([card]);
      }
    }

    return Column(
      children: [
        // Measures where the cards are, whatever is above them.
        RepaintBoundary(
          child: Column(
            spacing: Space.sm,
            children: [
              for (final row in rows)
                if (layout.narrow.contains(row.first))
                  HomeTiles(
                    leavesRoom: isArranging,
                    children: [for (final card in row) _card(card, shown)],
                  )
                else
                  _card(row.single, shown),
            ],
          ),
        ),
        if (isArranging) ...[
          if (hidden.isNotEmpty) ...[
            SettingsHeading(l10n.hiddenCards),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: Space.sm,
              children: [
                for (final card in hidden)
                  ActionChip(
                    avatar: const Icon(Icons.add_outlined),
                    label: Text(_nameOf(context, card)),
                    onPressed: () => _setShown(card, isShown: true),
                  ),
              ],
            ),
          ],
          // For the button that floats above the page.
          const SizedBox(height: 72),
        ] else if (shown.isEmpty)
          TextButton(
            onPressed: ref.read(isArrangingHomeProvider.notifier).start,
            child: Text(l10n.arrangeHome),
          ),
      ],
    );
  }

  Widget _card(HomeCard card, List<HomeCard> shown) {
    final isArranging = ref.watch(isArrangingHomeProvider);
    final isNarrow = ref.watch(
      settingsProvider.select((s) => s.home.narrow.contains(card)),
    );
    final content = switch (card) {
      HomeCard.fasting => const FastingCard(),
      HomeCard.date => const HijriDateCard(),
      HomeCard.times => const UpcomingTimes(),
      HomeCard.quran => const ContinueReadingButton(),
      HomeCard.memorize => const MemorizeTile(),
      HomeCard.dhikr => const DhikrTile(),
    };
    final at = shown.indexOf(card);
    final face = _Face(
      card,
      isNarrow: isNarrow,
      onResize: card.canBeNarrow && HomeTiles.fitBeside(context)
          ? () => _change((home) => home.withNarrow(card, isNarrow: !isNarrow))
          : null,
      onHide: () => _setShown(card, isShown: false),
      onMoveUp: at == 0 ? null : () => _move(card, shown[at - 1]),
      onMoveDown: at == shown.length - 1
          ? null
          : () => _move(card, shown[at + 1]),
    );
    return Glide(
      key: _keys[card],
      isOn: isArranging,
      child: Entrance(
        order: card.index < HomeCard.quran.index ? 1 : 2,
        child: DragTarget<HomeCard>(
          onWillAcceptWithDetails: (details) {
            if (details.data != card) _move(details.data, card);
            return true;
          },
          builder: (_, _, _) => LongPressDraggable<HomeCard>(
            data: card,
            delay: isArranging ? _holdAgain : _hold,
            maxSimultaneousDrags: 1,
            feedback: Builder(
              builder: (_) => SizedBox.fromSize(size: _lifted, child: face),
            ),
            onDragStarted: () {
              _lifted = _keys[card]!.currentContext!.size!;
              ref.read(isArrangingHomeProvider.notifier).start();
            },
            onDragUpdate: (details) => _scroller?.startAutoScrollIfNecessary(
              Rect.fromCenter(
                center: details.globalPosition,
                width: 1,
                height: _scrollEdge,
              ),
            ),
            onDragEnd: (_) => _scroller?.stopAutoScroll(),
            childWhenDragging: _Covered(
              cover: const _EmptyPlace(),
              child: content,
            ),
            child: _Covered(cover: isArranging ? face : null, child: content),
          ),
        ),
      ),
    );
  }
}

String _nameOf(BuildContext context, HomeCard card) => switch (card) {
  HomeCard.fasting => context.l10n.fasting,
  HomeCard.date => context.l10n.showHijriDate,
  HomeCard.times => context.l10n.prayerTimes,
  HomeCard.quran => context.l10n.navQuran,
  HomeCard.memorize => context.l10n.memorize,
  HomeCard.dhikr => context.l10n.tasbeeh,
};

/// A card with a [cover] of the same size. What is under it stays as it is, but
/// cannot be used.
class _Covered extends StatelessWidget {
  const new({required this.cover, required this.child});

  final Widget? cover;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      ExcludeFocus(
        excluding: cover != null,
        child: ExcludeSemantics(
          excluding: cover != null,
          child: IgnorePointer(ignoring: cover != null, child: child),
        ),
      ),
      if (cover case final cover?) Positioned.fill(child: cover),
    ],
  );
}

/// Where a lifted card will go.
class _EmptyPlace extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: Corners.card,
      border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
    ),
  );
}

/// A card while it is arranged: its name, and buttons to resize and hide it.
class _Face extends StatelessWidget {
  const new(
    this.card, {
    required this.isNarrow,
    required this.onResize,
    required this.onHide,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  final HomeCard card;
  final bool isNarrow;

  /// Null for a card that always needs the whole width.
  final VoidCallback? onResize;
  final VoidCallback onHide;

  /// For screen readers, in place of dragging.
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final words = WidgetsLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final name = _nameOf(context, card);
    return Card(
      semanticContainer: false,
      shape: RoundedRectangleBorder(
        borderRadius: Corners.card,
        side: BorderSide(color: colors.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xs),
        child: Row(
          children: [
            if (onResize case final onResize?)
              IconButton(
                tooltip: isNarrow ? l10n.fullWidth : l10n.halfWidth,
                onPressed: onResize,
                icon: Icon(
                  isNarrow
                      ? Icons.open_in_full_outlined
                      : Icons.close_fullscreen_outlined,
                ),
              )
            else
              SizedBox(
                width: 48,
                child: Icon(
                  Icons.drag_indicator_outlined,
                  color: colors.onSurfaceVariant,
                ),
              ),
            Expanded(
              child: Semantics(
                container: true,
                customSemanticsActions: {
                  CustomSemanticsAction(label: words.reorderItemUp): ?onMoveUp,
                  CustomSemanticsAction(label: words.reorderItemDown):
                      ?onMoveDown,
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.hideCard(name),
              onPressed: onHide,
              icon: const Icon(Icons.close_outlined),
            ),
          ],
        ),
      ),
    );
  }
}
