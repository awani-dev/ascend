import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a sheet from the bottom, as tall as its content, but never below the
/// status bar. It covers the tabs, which only distract from it. What it holds
/// is usually a [PartSheet] or a [SheetBody].
Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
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
    this.padding = Space.sheet,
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

/// A sheet with one part of a page. What is changed there counts at once, so
/// "Done" only closes it.
class PartSheet extends StatelessWidget {
  const new({
    required this.child,
    this.title,
    this.hint,
    this.hasTextField = false,
    super.key,
  });

  /// Null where [child] has a heading of its own.
  final String? title;

  /// What it is for.
  final String? hint;
  final bool hasTextField;
  final Widget child;

  @override
  Widget build(BuildContext context) => SheetBody(
    hasTextField: hasTextField,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final title?) SectionHeading(title),
        if (hint case final hint?)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: HintText(hint),
          ),
        if (title != null) const SizedBox(height: Space.md),
        child,
        const SizedBox(height: Space.lg),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.done),
        ),
      ],
    ),
  );
}
