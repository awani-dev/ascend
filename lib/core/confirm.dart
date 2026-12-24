import 'package:ascend/core/providers.dart';
import 'package:material_ui/material_ui.dart';

/// Asks before something that cannot be undone. [action] names what happens
/// and is also the title, unless there is another [title].
Future<bool> confirm(
  BuildContext context, {
  required String action,
  required String text,
  String? title,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title ?? action),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
