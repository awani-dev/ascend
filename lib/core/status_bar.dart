import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the phone's status bar is on screen.
final statusBarProvider = NotifierProvider<StatusBar, bool>(StatusBar.new);

final class StatusBar extends Notifier<bool> {
  @override
  bool build() => true;

  void show() => set(visible: true);

  void set({required bool visible}) {
    if (state == visible) return;
    state = visible;
    unawaited(
      ref.read(servicesProvider).device.showStatusBar(visible: visible),
    );
  }
}

/// Hides the status bar while the page in [child] scrolls down, and brings it
/// back when it scrolls up. Someone using a screen reader keeps it.
class HidesStatusBar extends ConsumerWidget {
  const new({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      NotificationListener<UserScrollNotification>(
        onNotification: (notification) {
          final metrics = notification.metrics;
          // A page that fits the screen has nothing to make room for.
          if (metrics.axis != Axis.vertical ||
              metrics.maxScrollExtent <= metrics.minScrollExtent) {
            return false;
          }
          final bar = ref.read(statusBarProvider.notifier);
          switch (notification.direction) {
            case ScrollDirection.reverse:
              bar.set(visible: MediaQuery.accessibleNavigationOf(context));
            case ScrollDirection.forward:
              bar.show();
            case ScrollDirection.idle:
          }
          return false;
        },
        child: child,
      );
}

/// What lies behind the status bar, so the clock stays readable over a page
/// that scrolls below it. Leaves together with the bar.
class StatusBarCover extends ConsumerWidget {
  const new({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Positioned(
    top: 0,
    left: 0,
    right: 0,
    height: MediaQuery.paddingOf(context).top,
    child: IgnorePointer(
      child: AnimatedOpacity(
        opacity: ref.watch(statusBarProvider) ? 1 : 0,
        duration: Motion.of(context, Motion.short),
        child: child,
      ),
    ),
  );
}

/// The page's colour, fading out downwards, so the status bar looks see-through
/// and its clock stays readable over what scrolls below.
class StatusBarFade extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).scaffoldBackgroundColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            surface.withValues(alpha: 0.92),
            surface.withValues(alpha: 0.75),
            surface.withValues(alpha: 0),
          ],
          stops: const [0, 0.6, 1],
        ),
      ),
      child: const SizedBox.expand(),
    );
  }
}

/// Keeps the room for the status bar while it is hidden, so that pages do not
/// jump when it leaves or returns.
class SteadyInsets extends StatefulWidget {
  const new({required this.child, super.key});
  final Widget child;

  @override
  State<SteadyInsets> createState() => _SteadyInsetsState();
}

class _SteadyInsetsState extends State<SteadyInsets> {
  Size? _size;
  double _top = 0;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // Another size, such as after turning the phone, has another bar.
    if (media.size != _size) {
      _size = media.size;
      _top = 0;
    }
    _top = math.max(_top, media.viewPadding.top);
    return MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(top: _top),
        viewPadding: media.viewPadding.copyWith(top: _top),
      ),
      child: widget.child,
    );
  }
}
