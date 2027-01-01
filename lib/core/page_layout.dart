import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/theme.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Small pieces shared by every page, so they look like one app.

/// What a page shows when it has nothing to list yet.
class EmptyState extends StatelessWidget {
  const new({
    required String this.text,
    this.icon,
    this.art,
    this.action,
    super.key,
  });

  /// After a search that found nothing. The field above has the way on.
  const new search({super.key})
    : icon = Icons.search_off_outlined,
      art = null,
      text = null,
      action = null;

  /// Where a place is needed first, with the way to choose one.
  const new place({required String this.text, super.key})
    : icon = Icons.add_location_alt_outlined,
      art = null,
      action = const _ChoosePlace();

  final IconData? icon;

  /// A picture in place of the icon.
  final Widget? art;
  final String? text;

  /// A button below the text.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            art ??
                Container(
                  width: 88,
                  height: 88,
                  decoration: ShapeDecoration(
                    color: colors.secondaryContainer,
                    shape: MaterialShapeBorder(
                      shape: MaterialShapes.cookie9Sided,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 40,
                    color: colors.onSecondaryContainer,
                  ),
                ),
            const SizedBox(height: 20),
            Text(
              text ?? context.l10n.noResults,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            if (action case final action?)
              Padding(padding: const EdgeInsets.only(top: 12), child: action),
          ],
        ),
      ),
    );
  }
}

class _ChoosePlace extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: () => unawaited(context.push('/location')),
    child: Text(context.l10n.chooseLocation),
  );
}

/// The name of a part of a page. Screen readers can jump from one to the next.
class SectionHeading extends StatelessWidget {
  const new(this.text, {this.padding = EdgeInsets.zero, super.key});

  final String text;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Semantics(
      container: true,
      header: true,
      child: Text(
        text,
        style: titleStyle(Theme.of(context).textTheme.titleLarge),
      ),
    ),
  );
}

/// The title of a page. It scrolls away with the page instead of staying.
class PageTitleBar extends StatelessWidget {
  const new({required this.title, this.actions, super.key});

  final String title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) =>
        // Its top padding is the room for the status bar.
        SliverAppBar(
          title: _WrappingTitle(title),
          toolbarHeight: _WrappingTitle.heightOf(
            context,
            title,
            actions,
            constraints.crossAxisExtent,
          ),
          actions: actions,
        ),
  );
}

/// The bar of a page that keeps it in place, as wide as the content below.
PreferredSizeWidget pageBar(
  BuildContext context, {
  required String title,
  List<Widget>? actions,
  PreferredSizeWidget? bottom,
  Color? backgroundColor,
}) => AlignedBar(
  AppBar(
    title: _WrappingTitle(title),
    toolbarHeight: _WrappingTitle.heightOf(
      context,
      title,
      actions,
      math.min(
        maxPageWidth,
        MediaQuery.sizeOf(context).width -
            MediaQuery.paddingOf(context).horizontal,
      ),
    ),
    actions: actions,
    bottom: bottom,
    backgroundColor: backgroundColor,
  ),
);

/// Keeps the buttons of [bar] near the content in a wide window.
class AlignedBar extends StatelessWidget implements PreferredSizeWidget {
  const new(this.bar, {super.key});
  final AppBar bar;

  @override
  Size get preferredSize => bar.preferredSize;

  @override
  Widget build(BuildContext context) => ReadableWidth(child: bar);
}

/// Goes on in a second line where the words are long or the text is large,
/// instead of ending in dots.
class _WrappingTitle extends StatelessWidget {
  const new(this.text);
  final String text;

  static const _maxLines = 3;

  /// Large text makes titles only this much larger, as they are large already
  /// and long words would break.
  static const _maxScale = 1.15;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textScaler: MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: _maxScale),
    softWrap: true,
    maxLines: _maxLines,
    overflow: TextOverflow.ellipsis,
  );

  /// The height of a bar of this [width], which must be known before it is
  /// laid out.
  static double heightOf(
    BuildContext context,
    String text,
    List<Widget>? actions,
    double width,
  ) {
    var room = width - 2 * NavigationToolbar.kMiddleSpacing;
    if (ModalRoute.of(context)?.impliesAppBarDismissal ?? false) {
      room -= kToolbarHeight;
    }
    for (final action in actions ?? const <Widget>[]) {
      room -= action is TextButton ? 96 : kMinInteractiveDimension;
    }
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: Theme.of(context).appBarTheme.titleTextStyle,
      ),
      textScaler: MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: _maxScale),
      textDirection: Directionality.of(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: _maxLines,
    )..layout(maxWidth: math.max(room, 0));
    final lines = painter.computeLineMetrics().length;
    final height = lines < 2 ? 0.0 : painter.height + 12;
    painter.dispose();
    return math.max(kToolbarHeight, height);
  }
}

/// A button at the end of the content, not of a wide window.
class _ContentEndLocation extends FloatingActionButtonLocation {
  const new();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometry) {
    final at = FloatingActionButtonLocation.endFloat.getOffset(geometry);
    final side = math.max(0, (geometry.scaffoldSize.width - maxPageWidth) / 2);
    return switch (geometry.textDirection) {
      TextDirection.ltr => at.translate(-side.toDouble(), 0),
      TextDirection.rtl => at.translate(side.toDouble(), 0),
    };
  }
}

/// A page behind the status bar, which leaves while the page scrolls down. Its
/// icons follow the theme. The [body] keeps room for it at the top.
class PageFrame extends StatelessWidget {
  const new({
    required this.body,
    this.floatingActionButton,
    this.hasOwnBar = false,
    super.key,
  });

  final Widget body;

  /// Whether [body] has a bar that moves by itself, and the status bar with it.
  final bool hasOwnBar;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: Theme.of(context).appBarTheme.systemOverlayStyle!,
    child: Scaffold(
      floatingActionButton: floatingActionButton,
      floatingActionButtonLocation: const _ContentEndLocation(),
      body: SafeArea(
        top: false,
        bottom: false,
        child: hasOwnBar
            ? body
            : Stack(
                children: [
                  HidesStatusBar(child: body),
                  const StatusBarCover(child: StatusBarFade()),
                ],
              ),
      ),
    ),
  );
}

/// Widest that text and cards grow. Tablets and landscape get margins instead
/// of long lines.
const maxPageWidth = 720.0;

/// Whether the window is as low as a phone on its side. There is more room
/// beside things than below them.
bool isLowWindow(BuildContext context) =>
    MediaQuery.sizeOf(context).height < 480;

/// Keeps [child] in the middle of a wide window.
class ReadableWidth extends StatelessWidget {
  const new({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxPageWidth),
      child: child,
    ),
  );
}

/// A page that scrolls as one piece, title included.
class ScrollPage extends StatelessWidget {
  const new({
    required this.title,
    required this.slivers,
    this.actions,
    this.controller,
    this.floatingActionButton,
    this.returnsToTop = false,
    this.besideArrow,
    super.key,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget>? actions;
  final ScrollController? controller;
  final Widget? floatingActionButton;

  /// Whether an arrow back to the top appears after scrolling down.
  final bool returnsToTop;

  /// Another button, which comes and goes with that arrow.
  final Widget? besideArrow;

  @override
  Widget build(BuildContext context) {
    // The margins belong to the slivers, so that they scroll the page too.
    final page = LayoutBuilder(
      builder: (_, constraints) => CustomScrollView(
        controller: controller,
        slivers: [
          for (final sliver in [
            PageTitleBar(title: title, actions: actions),
            ...slivers,
          ])
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: math.max(
                  0,
                  (constraints.maxWidth - maxPageWidth) / 2,
                ),
              ),
              sliver: sliver,
            ),
          // The bar at the bottom floats over the page.
          SliverToBoxAdapter(
            child: SizedBox(height: MediaQuery.paddingOf(context).bottom),
          ),
        ],
      ),
    );
    return PageFrame(
      floatingActionButton: floatingActionButton,
      body: returnsToTop ? BackToTop(beside: besideArrow, child: page) : page,
    );
  }
}

/// [children] one below the other, for a [ScrollPage].
Widget pageList({
  required List<Widget> children,
  required EdgeInsetsGeometry padding,
}) => SliverPadding(
  padding: padding,
  sliver: SliverList.list(children: children),
);

extension LargeText on BuildContext {
  /// Whether the phone's text size leaves too little room side by side.
  bool get hasLargeText => MediaQuery.textScalerOf(this).scale(1) > 1.3;
}
