import 'dart:math' as math;

import 'package:ascend/core/back_to_top.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/theme.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Small pieces shared by every page, so they look like one app.

/// What a page shows when it has nothing to list yet.
class EmptyState extends StatelessWidget {
  const new({required this.text, this.icon, this.art, this.action, super.key});

  final IconData? icon;

  /// A picture in place of the icon.
  final Widget? art;
  final String text;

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
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 40,
                    color: colors.onSecondaryContainer,
                  ),
                ),
            const SizedBox(height: 20),
            Text(
              text,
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
        style: context.titleFont(Theme.of(context).textTheme.titleLarge),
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
  Widget build(BuildContext context) =>
      // Its top padding is the room for the status bar.
      SliverAppBar(title: Text(title), actions: actions);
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
    super.key,
  });

  final String title;
  final List<Widget> slivers;
  final List<Widget>? actions;
  final ScrollController? controller;
  final Widget? floatingActionButton;

  /// Whether an arrow back to the top appears after scrolling down.
  final bool returnsToTop;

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
        ],
      ),
    );
    return PageFrame(
      floatingActionButton: floatingActionButton,
      body: returnsToTop ? BackToTop(child: page) : page,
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
