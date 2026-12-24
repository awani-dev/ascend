import 'dart:math';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_actions.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reader_bar.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Verses fade and grow into place as they are swiped.
class SettlingPage extends StatelessWidget {
  const new({
    required this.controller,
    required this.index,
    required this.initial,
    required this.child,
    super.key,
  });

  final PageController controller;
  final int index;
  final int initial;
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedBuilder(
          animation: controller,
          child: child,
          builder: (_, child) {
            final page =
                controller.hasClients &&
                    controller.position.hasContentDimensions
                ? controller.page!
                : initial.toDouble();
            final away = min((page - index).abs(), 1);
            return Opacity(
              opacity: 1 - 0.75 * away,
              child: Transform.scale(scale: 1 - 0.08 * away, child: child),
            );
          },
        );
}

class AyahPage extends ConsumerStatefulWidget {
  const new({
    required this.at,
    required this.segment,
    required this.surah,
    required this.isCurrent,
    required this.onShown,
    required this.onTurn,
    super.key,
  });

  final AyahRef at;
  final QuranSegment segment;
  final Surah surah;
  final bool isCurrent;
  final ValueChanged<Ayah> onShown;
  final ValueChanged<int> onTurn;

  @override
  ConsumerState<AyahPage> createState() => _AyahPageState();
}

class _AyahPageState extends ConsumerState<AyahPage> {
  /// How far past its end a long verse must be pulled to turn the page.
  static const _pullToTurn = 48.0;
  double _pulledBy = 0;
  bool _hasMore = false;

  bool _onScroll(Notification notification) {
    if (notification is ScrollStartNotification) _pulledBy = 0;
    if (notification
        case OverscrollNotification(:final overscroll, :final dragDetails?)
        when dragDetails.primaryDelta != 0) {
      final before = _pulledBy;
      _pulledBy += overscroll;
      if (before.abs() < _pullToTurn && _pulledBy.abs() >= _pullToTurn) {
        widget.onTurn(_pulledBy > 0 ? 1 : -1);
      }
    }
    final metrics = switch (notification) {
      ScrollMetricsNotification(:final metrics) => metrics,
      ScrollUpdateNotification(:final metrics) => metrics,
      _ => null,
    };
    if (metrics != null && (metrics.extentAfter > 8) != _hasMore) {
      // Metrics may arrive while the page is being laid out.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _hasMore = metrics.extentAfter > 8);
      });
    }
    // The page view must not mistake it for its own.
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final size = ref.watch(settingsProvider.select((s) => s.quran.fontSize));
    final loaded = ref.watch(segmentAyahsProvider(widget.segment));
    final ayah = loaded.value?.where((a) => a.ref == widget.at).firstOrNull;
    if (ayah == null) {
      return Unread(
        hasFailed: loaded.hasError,
        onRetry: () => ref.invalidate(segmentAyahsProvider(widget.segment)),
      );
    }
    if (widget.isCurrent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onShown(ayah);
      });
    }
    final isRead = ref.watch(
      readingProgressProvider.select(
        (p) => p.value?.read.contains(widget.at) ?? false,
      ),
    );
    final style = ref.quranStyle(size, height: 2.1, color: colors.onSurface);
    final (:basmala, :body) = ayah.layoutParts;
    return Stack(
      children: [
        LayoutBuilder(
          builder: (context, constraints) => NotificationListener<Notification>(
            onNotification: _onScroll,
            child: SingleChildScrollView(
              // Only a verse longer than the page scrolls by itself.
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                24,
                readerBarHeight(context),
                24,
                104,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: max(
                    0,
                    constraints.maxHeight - readerBarHeight(context) - 104,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Semantics(
                      label: format.digits(
                        '${widget.surah.name(context)} ${widget.at.ayah}',
                      ),
                      excludeSemantics: true,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StarBadge(
                            format.digits(widget.at.ayah),
                            filled: isRead,
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              widget.surah.name(context),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (basmala != null)
                      Text(
                        basmala,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: style.copyWith(color: colors.primary),
                      ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: body),
                          TextSpan(
                            text: ' ${ayahMarker(widget.at.ayah)}',
                            style: TextStyle(
                              // Other fonts may put the number beside the sign.
                              fontFamily: QuranFont.amiriQuran.family,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                      style: style,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                    ),
                    const SizedBox(height: 20),
                    AyahActions(ayah: ayah, surah: widget.surah),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_hasMore)
          Positioned(
            left: 0,
            right: 0,
            bottom: 72,
            child: IgnorePointer(
              child: Center(
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: colors.surfaceContainerHigh,
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down_outlined,
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
