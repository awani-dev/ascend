import 'dart:async';
import 'dart:math';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/skeleton.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/unread.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_actions.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reader_bar.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/quran/presentation/verse_meaning.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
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
    final loaded = ref.watch(segmentAyahsProvider(widget.segment));
    final ayah = loaded.value?.where((a) => a.ref == widget.at).firstOrNull;
    if (ayah == null) {
      return Unread(
        hasFailed: loaded.hasError,
        skeleton: const Skeleton.text(),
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
                  // A short verse still has the whole page around it.
                  minWidth: double.infinity,
                  minHeight: max(
                    0,
                    constraints.maxHeight - readerBarHeight(context) - 104,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _Heading(
                      surah: widget.surah,
                      ayah: widget.at.ayah,
                      isRead: isRead,
                    ),
                    const SizedBox(height: 16),
                    _AyahText(ayah),
                    if (ref.shows(context, Words.translation, TextPlace.quran))
                      // With its footnotes.
                      InkWell(
                        borderRadius: Corners.field,
                        onTap: () => unawaited(
                          showMeaning(
                            context,
                            ayah,
                            widget.surah,
                            opened: QuranMeaning.english,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(Space.sm),
                          child: VerseTranslation(ayah),
                        ),
                      ),
                    const SizedBox(height: Space.sm),
                    MeaningButton(ayah, widget.surah),
                    const SizedBox(height: Space.sm),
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

/// Which verse it is, in a star that is filled once it was read.
class _Heading extends ConsumerWidget {
  const new({required this.surah, required this.ayah, required this.isRead});

  final Surah surah;
  final int ayah;
  final bool isRead;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    return Semantics(
      label: format.digits('${surah.name(context)} $ayah'),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StarBadge(format.digits(ayah), filled: isRead),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              surah.name(context),
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The words of one verse, with its number at the end.
class _AyahText extends ConsumerWidget {
  const new(this.ayah);
  final Ayah ayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final size = ref.watch(settingsProvider.select((s) => s.quran.fontSize));
    final style = ref.quranStyle(size, height: 2.1, color: colors.onSurface);
    final (:basmala, :body) = ayah.layoutParts;
    return Column(
      children: [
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
                text: ' ${ayahMarker(ayah.ref.ayah)}',
                style: ayahMarkerStyle.copyWith(color: colors.primary),
              ),
            ],
          ),
          style: style,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
        ),
      ],
    );
  }
}
