import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/dhikr_text.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/sharing/presentation/image_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What to do with the dhikr in view: count it, take one back, turn the page,
/// share it, or start the set again.
/// It stays in place while the pages turn, so a finger, a key or a screen
/// reader can go on from one dhikr to the next.
class AthkarReaderDock extends ConsumerWidget {
  const new({
    required this.dhikr,
    required this.count,
    required this.position,
    required this.isUntouched,
    required this.onCount,
    required this.onUndo,
    required this.onStartAgain,
    required this.onPrevious,
    required this.onNext,
    required this.onDone,
    super.key,
  });

  final Dhikr dhikr;
  final int count;
  final String position;

  /// Whether nothing of the set was counted yet.
  final bool isUntouched;
  final VoidCallback onCount;
  final VoidCallback? onUndo;
  final VoidCallback onStartAgain;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// Leaves the page, once every dhikr is said.
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final said = ref.wordsOf(context, dhikr);
    // The text as published, with its source.
    final shared = [
      said.arabic,
      if (ref.shows(context, Words.transliteration, TextPlace.athkar))
        ?said.latin,
      if (ref.shows(context, Words.translation, TextPlace.athkar)) ?said.words,
      said.source,
    ].join('\n\n');
    final pages = MaterialLocalizations.of(context);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Message(isUntouched: isUntouched, onDone: onDone),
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
                _DockButton(
                  icon: Icons.restart_alt_outlined,
                  tooltip: l10n.startAgain,
                  onPressed: isUntouched ? null : onStartAgain,
                ),
              ],
            ),
            const SizedBox(height: 4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              // Sharing stands at the edges, away from a thumb that counts.
              child: Row(
                children: [
                  _DockButton(
                    icon: Icons.share_outlined,
                    tooltip: l10n.share,
                    onPressed: () => unawaited(shareText(shared)),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _DockButton(
                          icon: Icons.chevron_left_outlined,
                          tooltip: pages.previousPageTooltip,
                          onPressed: onPrevious,
                        ),
                        // On one line, also in large text.
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ValuePill(position),
                          ),
                        ),
                        _DockButton(
                          icon: Icons.chevron_right_outlined,
                          tooltip: pages.nextPageTooltip,
                          onPressed: onNext,
                        ),
                      ],
                    ),
                  ),
                  ImageButton(said, place: TextPlace.athkar),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How to begin, and at the end that all is said.
class _Message extends StatelessWidget {
  const new({required this.isUntouched, required this.onDone});

  final bool isUntouched;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    // Above the number, where the next tap of a quick finger does not land on
    // it.
    return FadeSwitcher(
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
                style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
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
                        : Padding(
                            padding: const EdgeInsets.all(14),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                format.digits(total - count),
                                style: theme.textTheme.headlineMedium,
                              ),
                            ),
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
