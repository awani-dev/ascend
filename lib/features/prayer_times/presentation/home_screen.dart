import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/fasting/presentation/fasting_line.dart';
import 'package:ascend/features/moon/presentation/moon_screen.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/next_prayer_panel.dart';
import 'package:ascend/features/prayer_times/presentation/prayer_strip.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_screen.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/quran/presentation/continue_button.dart';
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
  final _under = ValueNotifier<({double from, double to})>((from: 0, to: 0));

  /// The land at the foot of the sky already has the page's colour.
  static const _land = 24.0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final sky = _skyKey.currentContext?.findRenderObject();
      if (sky is! RenderBox || !sky.hasSize) return;
      double down(double y) => (y / (sky.size.height - _land)).clamp(0, 1);
      _under.value = (
        from: down(_scroll.offset),
        to: down(_scroll.offset + MediaQuery.paddingOf(context).top),
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    _under.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final schedule = ref.watch(scheduleProvider);
    final place = ref.watch(settingsProvider.select((s) => s.place));
    final language = context.languageCode;
    final top = MediaQuery.paddingOf(context).top;
    // Part of the sky, so it scrolls away with it.
    final bar = Padding(
      padding: EdgeInsets.only(top: top),
      child: SizedBox(
        height: kToolbarHeight,
        child: AppBar(
          primary: false,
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
              place?.nameFor(language) ?? l10n.chooseLocation,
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
            IconButton(
              tooltip: l10n.calendar,
              onPressed: () => unawaited(context.push('/calendar')),
              icon: const Icon(Icons.calendar_month_outlined),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
    final hasTimes = ref.watch(positionProvider.select((p) => p != null));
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
                          ? NoLocation(bar: bar)
                          : NoTimes(bar: bar),
                    ),
                  ReadableWidth(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: Column(
                        children: [
                          const BlockedWarning(),
                          if (hasTimes)
                            Entrance(
                              order: 1,
                              child: PrayerStrip(
                                onTap: () => unawaited(context.push('/day')),
                              ),
                            ),
                          if (schedule != null)
                            const Entrance(order: 1, child: _DateLine()),
                          const Entrance(order: 1, child: FastingQuestion()),
                          const SizedBox(height: 8),
                          // The one main button, unless the sky has it.
                          Entrance(
                            order: 2,
                            child: ContinueReadingButton(isMain: hasTimes),
                          ),
                          const SizedBox(height: 12),
                          const Entrance(order: 2, child: DhikrTiles()),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          StatusBarCover(child: _StatusStrip(under: _under)),
        ],
      ),
    );
  }
}

/// The moon and the Hijri date, with the fast at the far end, or below them
/// when large text leaves no room.
class _DateLine extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 4),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [MoonDate(), FastingNote()],
      ),
    ),
  );
}

/// Keeps the clock and battery readable: it has the colours of the sky that is
/// passing below it, and then those of the page.
class _StatusStrip extends ConsumerWidget {
  const new({required this.under});
  final ValueNotifier<({double from, double to})> under;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = ref.watch(skyProvider);
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: under,
      builder: (_, under, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: under.from < 1
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
              )
            : theme.appBarTheme.systemOverlayStyle!,
        child: DecoratedBox(
          decoration: under.to == 0
              ? const BoxDecoration()
              : BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      for (final down in [under.from, under.to])
                        if (down < 1)
                          sky.colorAt(down)
                        else
                          theme.colorScheme.surface,
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
