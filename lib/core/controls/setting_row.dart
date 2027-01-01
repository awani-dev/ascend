import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// What it is at the start, and what it is set to at the end. A tap opens a
/// sheet with the choice, or a page. Large text puts one below the other.
class SettingRow extends StatelessWidget {
  const new({
    required this.label,
    required this.onTap,
    this.value = '',
    this.hint,
    this.opensPage = false,
    super.key,
  });

  final String label;
  final String value;

  /// What the value means right now. What never changes belongs in the sheet.
  final String? hint;
  final bool opensPage;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final quiet = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final isStacked = context.hasLargeText;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: isStacked || value.isEmpty
          ? Text(label)
          // The value moves below a label that needs the room.
          : SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: Space.lg,
                children: [
                  Text(label),
                  Text(value, style: quiet),
                ],
              ),
            ),
      subtitle: switch ([if (isStacked && value.isNotEmpty) value, ?hint]) {
        [] => null,
        final lines => Text(lines.join('\n')),
      },
      trailing: onTap == null
          ? null
          : opensPage
          ? const Icon(Icons.chevron_right_outlined)
          : choiceIcon,
      onTap: onTap,
    );
  }
}
