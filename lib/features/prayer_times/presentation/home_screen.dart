import 'dart:async';

import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/fasting/presentation/fasting_question.dart';
import 'package:ascend/features/hijri/presentation/hijri_date_card.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/presentation/compass_providers.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/next_prayer_panel.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/upcoming_times.dart';
import 'package:ascend/features/quran/presentation/continue_button.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/memorize_tile.dart';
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

  /// The part of the sky that is under the status bar, from 0 (overhead) to 1.
  final _behindStatusBar = ValueNotifier<({double from, double to})>((
    from: 0,
    to: 0,
  ));

  /// The land at the foot of the sky already has the page's colour.
  static const _land = 24.0;

  /// As low as a button may be, so that everything is in view.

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

  @override
  Widget build(BuildContext context) {
    final schedule = ref.watch(prayerScheduleProvider);
    const bar = _Bar();
    final hasTimes = ref.watch(prayerPositionProvider.select((p) => p != null));
    return Scaffold(
      body: Stack(
        children: [
          HidesStatusBar(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                children: [
                  // The key marks the sky, so the page can tell when it has
                  // scrolled away.
                  if (hasTimes)
                    NextPrayerPanel(skyKey: _skyKey, bar: bar)
                  else
                    KeyedSubtree(
                      key: _skyKey,
                      child: schedule == null
                          ? const NoLocationMessage(bar: bar)
                          : const NoTimesMessage(bar: bar),
                    ),
                  ReadableWidth(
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
                          const Entrance(order: 1, child: HijriDateCard()),
                          const SizedBox(height: Space.sm),
                          const Entrance(order: 1, child: IftarCard()),
                          if (hasTimes) ...[
                            const Entrance(order: 1, child: UpcomingTimes()),
                            const SizedBox(height: Space.sm),
                          ],
                          Entrance(
                            order: 2,
                            child: HomeTiles(
                              children: [
                                const ContinueReadingButton(),
                                if (ref.watch(hasMemorizeTileProvider))
                                  const MemorizeTile(),
                              ],
                            ),
                          ),
                          const SizedBox(height: Space.sm),
                          const Entrance(order: 2, child: DhikrTile()),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          StatusBarCover(
            child: _StatusStrip(behindStatusBar: _behindStatusBar),
          ),
        ],
      ),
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

  static const _height = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final place = ref.watch(settingsProvider.select((s) => s.place));
    return Padding(
      padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
      child: SizedBox(
        height: _height,
        child: AppBar(
          primary: false,
          toolbarHeight: _height,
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
