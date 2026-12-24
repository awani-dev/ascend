import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:material_ui/material_ui.dart';

/// In place of content that is not there: a sign of waiting if it takes long,
/// or a way to try again if it could not be read. Never to be mistaken for a
/// list with nothing in it.
class Unread extends StatelessWidget {
  const new({required this.hasFailed, required this.onRetry, super.key})
    : isRow = false;

  /// For a small part of a page.
  const new row({required this.hasFailed, required this.onRetry, super.key})
    : isRow = true;

  final bool hasFailed;
  final VoidCallback onRetry;
  final bool isRow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!hasFailed) return isRow ? const SizedBox.shrink() : const _Waiting();
    final retry = TextButton(onPressed: onRetry, child: Text(l10n.tryAgain));
    return Semantics(
      liveRegion: true,
      child: isRow
          ? ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.error_outline_outlined),
              title: Text(l10n.notLoaded),
              trailing: retry,
            )
          : EmptyState(
              icon: Icons.error_outline_outlined,
              text: l10n.notLoaded,
              action: retry,
            ),
    );
  }
}

/// Most content is there within a frame or two, which should not flicker.
class _Waiting extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween<double>(begin: 0, end: 1),
    duration: const Duration(milliseconds: 600),
    curve: const Interval(0.7, 1, curve: Motion.curve),
    builder: (_, opacity, child) => opacity == 0
        ? const SizedBox.expand()
        : Opacity(opacity: opacity, child: child),
    child: const Center(child: CircularProgressIndicator()),
  );
}
