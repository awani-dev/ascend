import 'dart:async';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/fasting/presentation/fasting_pill.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/presentation/arranged_cards.dart';
import 'package:ascend/features/prayer_times/presentation/compass_providers.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/next_prayer_panel.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_over_cards.dart';
import 'package:ascend/features/prayer_times/presentation/sky_path.dart';
import 'package:ascend/features/support/presentation/support_view.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();
  final _skyKey = GlobalKey();

  /// Keeps the cards still under the finger while they are arranged.
  double? _skyWhileArranging;

  /// The part of the sky that is under the status bar, from 0 (overhead) to 1.
  final _behindStatusBar = ValueNotifier<({double from, double to})>((
    from: 0,
    to: 0,
  ));

  /// The land at the foot of the sky already has the page's colour.
  static const _land = 24.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final sky = _skyKey.currentContext?.findRenderObject();
      if (sky is! RenderBox || !sky.hasSize) return;
      double down(double y) => (y / (sky.size.height - _land)).clamp(0, 1);
      _behindStatusBar.value = (
        from: down(_scroll.offset),
        to: down(_scroll.offset + MediaQuery.paddingOf(context).top),
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _behindStatusBar.dispose();
    super.dispose();
  }

  /// On a phone the page scrolls only where the cards leave the sky too little
  /// room, as with large text.
  Widget _skyOver(Widget cards, BoxConstraints window) {
    final (:usual, :least) = SkyPath.skyHeights(context, window.maxWidth);
    final fixed = _skyWhileArranging ?? (window.maxWidth < 600 ? null : usual);
    return SkyOverCards(
      window: window.maxHeight,
      leastSky: fixed ?? least,
      mostSky: fixed ?? double.infinity,
      // The key marks the sky, so the page can tell when it has scrolled away.
      sky: NextPrayerPanel(skyKey: _skyKey, bar: const _Bar()),
      cards: cards,
    );
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(prayerScheduleProvider);
    final hasTimes = ref.watch(prayerPositionProvider.select((p) => p != null));
    final isArranging = ref.watch(isArrangingHomeProvider);
    final stopArranging = ref.read(isArrangingHomeProvider.notifier).stop;
    if (!isArranging) {
      _skyWhileArranging = null;
    } else if (_skyKey.currentContext?.findRenderObject() case RenderBox(
      hasSize: true,
      :final size,
    )) {
      _skyWhileArranging ??= size.height;
    }
    final cards = ReadableWidth(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.lg,
          Space.md,
          Space.lg,
          Space.lg,
        ),
        child: Column(
          children: [
            const DeliveryWarning(),
            const ForbiddenTimeNotice(),
            const FastingPill(),
            ArrangedCards(hasTimes: hasTimes),
            if (hasTimes && !isArranging) const SupportCard(),
            // For the button that floats above the page.
            if (isArranging) const SizedBox(height: 72),
          ],
        ),
      ),
    );
    final page = Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: isArranging
          ? FloatingActionButton.extended(
              onPressed: stopArranging,
              icon: const Icon(Icons.check_outlined),
              label: Text(context.l10n.done),
            )
          : null,
      body: Stack(
        children: [
          HidesStatusBar(
            child: LayoutBuilder(
              builder: (context, window) => SingleChildScrollView(
                controller: _scroll,
                child: hasTimes
                    ? _skyOver(cards, window)
                    : Column(
                        children: [
                          KeyedSubtree(
                            key: _skyKey,
                            child: schedule == null
                                ? const NoLocationMessage(bar: _Bar())
                                : const NoTimesMessage(bar: _Bar()),
                          ),
                          cards,
                        ],
                      ),
              ),
            ),
          ),
          StatusBarCover(
            child: _StatusStrip(behindStatusBar: _behindStatusBar),
          ),
        ],
      ),
    );
    return PopScope(
      canPop: !isArranging,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) stopArranging();
      },
      child: page,
    );
  }
}

/// The status bar is see-through over the sky. Once the page is below it, a
/// soft fade keeps the clock and battery readable.
class _StatusStrip extends StatelessWidget {
  const new({required this.behindStatusBar});
  final ValueNotifier<({double from, double to})> behindStatusBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: behindStatusBar,
      builder: (_, span, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: span.to < 1
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
              )
            : theme.appBarTheme.systemOverlayStyle!,
        child: span.to < 1 ? const SizedBox.expand() : const StatusBarFade(),
      ),
    );
  }
}

/// The place and the compass. Part of the sky, so it scrolls away with it.
class _Bar extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final place = ref.watch(settingsProvider.select((s) => s.place));
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: SizedBox(
        height: SkyPath.barHeight,
        child: AppBar(
          primary: false,
          toolbarHeight: SkyPath.barHeight,
          backgroundColor: Colors.transparent,
          foregroundColor: Sky.foreground,
          systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: Colors.transparent,
          ),
          titleSpacing: 12,
          title: TextButton.icon(
            style: TextButton.styleFrom(foregroundColor: Sky.foreground),
            onPressed: () => unawaited(context.push('/location')),
            icon: const Icon(Icons.place_outlined),
            label: Text(
              place?.nameFor(context.languageCode) ?? l10n.chooseLocation,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          actions: [
            Listener(
              onPointerDown: (_) => warmUpCompass(context),
              child: IconButton(
                tooltip: l10n.qibla,
                onPressed: () => unawaited(context.push('/qibla')),
                icon: const Icon(Icons.explore_outlined),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
