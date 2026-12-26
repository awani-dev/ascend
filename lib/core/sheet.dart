import 'package:material_ui/material_ui.dart';

/// Opens a sheet from the bottom, as tall as its content, but never below the
/// status bar. What it holds is usually a [SheetBody].
Future<T?> showSheet<T>(
  BuildContext context,
  WidgetBuilder builder, {
  bool isOverTabs = false,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  useRootNavigator: isOverTabs,
  builder: builder,
);

/// To close a sheet or a dialog after something was awaited. By then the user
/// may have closed it, and the page below must stay.
extension CloseIfOpen on ModalRoute<Object?> {
  void closeIfOpen([Object? result]) {
    if (isCurrent) navigator?.pop(result);
  }
}

/// The content of a sheet, which scrolls where the screen is too small.
class SheetBody extends StatelessWidget {
  const new({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
    this.hasTextField = false,
    super.key,
  });

  final EdgeInsets padding;

  /// Leaves room for the keyboard, which would cover it otherwise.
  final bool hasTextField;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      child: SingleChildScrollView(padding: padding, child: child),
    );
    if (!hasTextField) return body;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: body,
    );
  }
}
