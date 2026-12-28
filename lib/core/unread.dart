import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// In place of content that is not there: its outline if it takes long, or a
/// way to try again if it could not be read. Never to be mistaken for a list
/// with nothing in it.
class Unread extends StatelessWidget {
  const new({
    required this.hasFailed,
    required this.onRetry,
    this.skeleton = const Skeleton(),
    super.key,
  }) : isRow = false;

  /// For a small part of a page.
  const new row({required this.hasFailed, required this.onRetry, super.key})
    : skeleton = const Skeleton.row(),
      isRow = true;

  final bool hasFailed;
  final VoidCallback onRetry;
  final Skeleton skeleton;
  final bool isRow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (!hasFailed) return skeleton;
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
