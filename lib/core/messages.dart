import 'package:material_ui/material_ui.dart';

extension Messages on ScaffoldMessengerState {
  /// Shows [text] at the bottom, in place of the message that is there now. It
  /// leaves by itself, also when it offers an [action] such as an undo.
  void say(String text, {({String label, VoidCallback onTap})? action}) => this
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        persist: false,
        action: action == null
            ? null
            : SnackBarAction(label: action.label, onPressed: action.onTap),
      ),
    );
}
