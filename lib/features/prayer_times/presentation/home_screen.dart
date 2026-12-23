import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/status_bar.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_card.dart';
import 'package:ascend/features/prayer_times/presentation/day_times.dart';
import 'package:ascend/features/prayer_times/presentation/next_prayer_panel.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_screen.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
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
    AppBar bar({required bool isPrimary}) => AppBar(
      primary: isPrimary,
      backgroundColor: isPrimary
          ? ref.watch(skyProvider).top
          : Colors.transparent,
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
    );
    if (schedule == null) {
      return Scaffold(appBar: bar(isPrimary: true), body: const _NoLocation());
    }
    return Scaffold(
      body: Stack(
        children: [
          HidesStatusBar(
            child: SingleChildScrollView(
              controller: _scroll,
              child: Column(
                children: [
                  NextPrayerPanel(
                    skyKey: _skyKey,
                    bar: Padding(
                      padding: EdgeInsets.only(top: top),
                      child: SizedBox(
                        height: kToolbarHeight,
                        child: bar(isPrimary: false),
                      ),
                    ),
                  ),
                  const ReadableWidth(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: Column(
                        children: [
                          Entrance(order: 1, child: _AthkarCard()),
                          Entrance(order: 1, child: TasbeehCard()),
                          SizedBox(height: 12),
                          Entrance(
                            order: 2,
                            child: Card(
                              child: Padding(
                                padding: EdgeInsets.all(8),
                                child: Column(
                                  children: [DayHeader(), DayTimes()],
                                ),
                              ),
                            ),
                          ),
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

class _NoLocation extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(context.l10n.locationNeeded, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => unawaited(context.push('/location')),
            child: Text(context.l10n.chooseLocation),
          ),
        ],
      ),
    ),
  );
}

class _AthkarCard extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(activeAthkarProvider);
    if (window == null) {
      return const FadeSwitcher(child: SizedBox(width: double.infinity));
    }
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final zone = ref.watch(scheduleProvider)!.place.zoneId;
    final (moment, title) = switch (window.period) {
      AthkarPeriod.morning => (SkyMoment.sunrise, l10n.morningAthkar),
      AthkarPeriod.evening => (SkyMoment.maghrib, l10n.eveningAthkar),
    };
    return FadeSwitcher(
      child: Padding(
        key: ValueKey(window.period),
        padding: const EdgeInsets.only(bottom: 12),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 4,
            ),
            leading: SkyGlyph(moment, size: 44),
            title: Text(title),
            subtitle: Text(l10n.untilTime(format.time(window.end, zone))),
            trailing: const Icon(Icons.chevron_right_outlined),
            onTap: () => unawaited(
              context.push('/read-athkar/${window.period.categoryId}'),
            ),
          ),
        ),
      ),
    );
  }
}
