import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/features/fasting/presentation/fasting_question.dart';
import 'package:ascend/features/moon/presentation/moon_screen.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/presentation/day_times.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/next_prayer_panel.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_screen.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/quran/presentation/continue_button.dart';
import 'package:ascend/features/zad/presentation/home_row.dart';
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
    final l10n = context.l10n;
    final schedule = ref.watch(prayerScheduleProvider);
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
                          ? NoLocationMessage(bar: bar)
                          : NoTimesMessage(bar: bar),
                    ),
                  ReadableWidth(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Column(
                        children: [
                          const DeliveryWarning(),
                          const ForbiddenTimeNotice(),
                          if (hasTimes) ...[
                            const Entrance(order: 1, child: _DateLine()),
                            const SizedBox(height: 8),
                          ],
                          // The one main button, unless the sky has it.
                          Entrance(
                            order: 1,
                            child: ContinueReadingButton(isMain: hasTimes),
                          ),
                          const Entrance(order: 1, child: HifzHomeRow()),
                          const SizedBox(height: 8),
                          const Entrance(order: 1, child: DhikrButtons()),
                          if (hasTimes) ...[
                            const SizedBox(height: 8),
                            const Entrance(order: 2, child: DayTimes()),
                          ],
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

/// The moon and the Hijri date, with the fast of today beside it, or the
/// question about it below.
class _DateLine extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const MoonDate(),
              FastingNote(
                color: colors.onSurfaceVariant,
                activeColor: colors.primary,
              ),
            ],
          ),
        ),
        const FastingQuestion(),
      ],
    );
  }
}

/// Keeps the clock and battery readable: it has the colours of the sky that is
/// passing below it, and then those of the page.
class _StatusStrip extends ConsumerWidget {
  const new({required this.behindStatusBar});
  final ValueNotifier<({double from, double to})> behindStatusBar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = ref.watch(skyProvider);
    final theme = Theme.of(context);
    return ValueListenableBuilder(
      valueListenable: behindStatusBar,
      builder: (_, span, _) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: span.from < 1
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
              )
            : theme.appBarTheme.systemOverlayStyle!,
        child: DecoratedBox(
          decoration: span.to == 0
              ? const BoxDecoration()
              : BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      for (final down in [span.from, span.to])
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
