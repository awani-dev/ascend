import 'dart:async';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/presentation/compass_providers.dart';
import 'package:ascend/features/prayer_times/presentation/day_part_card.dart';
import 'package:ascend/features/prayer_times/presentation/day_times.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/next_prayer_card.dart';
import 'package:ascend/features/support/presentation/support_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The next prayer, all times of the day, and how much of it is left.
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPlace = ref.watch(prayerScheduleProvider.select((s) => s != null));
    final hasTimes = ref.watch(prayerPositionProvider.select((p) => p != null));
    return PageFrame(
      body: Padding(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Part([
                const _Header(),
                const SizedBox(height: Space.sm),
                if (hasTimes)
                  const NextPrayerCard()
                else if (hasPlace)
                  const NoTimesMessage()
                else
                  const NoLocationMessage(),
              ]),
            ),
            if (hasTimes)
              // It stays in view, except where it would take much of a low
              // window.
              if (isLowWindow(context))
                const SliverToBoxAdapter(child: _DayPart())
              else
                const PinnedHeaderSliver(child: _DayPart()),
            SliverToBoxAdapter(
              child: _Part([
                const DeliveryWarning(),
                if (hasTimes) ...[
                  const DayTimes(),
                  const SizedBox(height: Space.sm),
                  const SupportCard(),
                ],
                // The bar at the bottom floats over the page.
                SizedBox(
                  height: Space.lg + MediaQuery.paddingOf(context).bottom,
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

/// Some of the page, with the margins of a page.
class _Part extends StatelessWidget {
  const new(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ReadableWidth(
    child: Padding(
      padding: Space.page,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// What is left of the day, on the colour of the page, as the rest scrolls
/// below it.
class _DayPart extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.surface,
    child: const _Part([
      SizedBox(height: Space.sm),
      DayPartCard(),
      SizedBox(height: Space.sm),
    ]),
  );
}

/// Today in both calendars, which opens the calendar, and the way to the Qibla.
class _Header extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    // Without a city nobody knows when the day begins.
    final hijri = ref.watch(hijriTodayProvider);
    void openQibla() => unawaited(context.push('/qibla'));
    const compass = Icon(Icons.explore_outlined);
    return Row(
      spacing: Space.sm,
      children: [
        Expanded(
          child: Tooltip(
            message: l10n.calendar,
            child: Semantics(
              button: true,
              child: Material(
                color: colors.secondaryContainer,
                borderRadius: Corners.inner,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => unawaited(context.push('/calendar')),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.md,
                      vertical: Space.xs,
                    ),
                    child: Row(
                      spacing: Space.md,
                      children: [
                        Icon(
                          Icons.calendar_month_outlined,
                          color: colors.onSecondaryContainer,
                        ),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  hijri == null
                                      ? l10n.calendar
                                      : format.hijri(hijri),
                                  style: text.titleMedium?.copyWith(
                                    color: colors.onSecondaryContainer,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  format.fullDate(ref.watch(todayProvider)),
                                  style: text.bodySmall?.copyWith(
                                    color: colors.onSecondaryContainer,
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
              ),
            ),
          ),
        ),
        Listener(
          onPointerDown: (_) => warmUpCompass(context),
          child: context.hasLargeText
              ? IconButton.filledTonal(
                  tooltip: l10n.qibla,
                  onPressed: openQibla,
                  icon: compass,
                )
              : FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.square(56),
                    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
                    shape: const RoundedRectangleBorder(
                      borderRadius: Corners.inner,
                    ),
                  ),
                  onPressed: openQibla,
                  icon: compass,
                  label: Text(l10n.qibla),
                ),
        ),
      ],
    );
  }
}
