import 'package:material_ui/material_ui.dart';

/// The search field of every page. A button clears it.
class SearchField extends StatefulWidget {
  const new({
    required this.hint,
    required this.onChanged,
    this.controller,
    this.action,
    super.key,
  });

  final String hint;
  final ValueChanged<String> onChanged;

  /// For pages that change the text themselves.
  final TextEditingController? controller;

  /// A button that stays at the end of the field.
  final Widget? action;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final _own = TextEditingController();
  final _focus = FocusNode();

  TextEditingController get _controller => widget.controller ?? _own;

  @override
  void dispose() {
    _own.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    // Clearing is mostly the start of another search.
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) => SearchBar(
    controller: _controller,
    focusNode: _focus,
    hintText: widget.hint,
    elevation: const WidgetStatePropertyAll(0),
    leading: const Icon(Icons.search_outlined),
    trailing: [
      ValueListenableBuilder(
        valueListenable: _controller,
        builder: (context, value, _) => value.text.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                tooltip: MaterialLocalizations.of(context).clearButtonTooltip,
                icon: const Icon(Icons.close_outlined),
                onPressed: _clear,
              ),
      ),
      ?widget.action,
    ],
    onChanged: widget.onChanged,
  );
}
