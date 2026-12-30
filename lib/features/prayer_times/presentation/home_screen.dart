import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/hues.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/roomy_column.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/presentation/arranged_cards.dart';
import 'package:ascend/features/prayer_times/presentation/compass_providers.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/next_prayer_card.dart';
import 'package:ascend/features/support/presentation/support_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The next prayer, all prayers of the day, and what there is to do now.
class HomeScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPlace = ref.watch(prayerScheduleProvider.select((s) => s != null));
    final hasTimes = ref.watch(prayerPositionProvider.select((p) => p != null));
    final isArranging = ref.watch(isArrangingHomeProvider);
    final stopArranging = ref.read(isArrangingHomeProvider.notifier).stop;
    return PopScope(
      canPop: !isArranging,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) stopArranging();
      },
      child: PageFrame(
        floatingActionButton: isArranging
            ? FloatingActionButton.extended(
                onPressed: stopArranging,
                icon: const Icon(Icons.check_outlined),
                label: Text(context.l10n.done),
              )
            : null,
        body: LayoutBuilder(
          builder: (context, window) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              Space.lg,
              MediaQuery.paddingOf(context).top,
              Space.lg,
              Space.sm,
            ),
            child: ReadableWidth(
              child: ConstrainedBox(
                // As high as the window, so that no part of it stays empty.
                constraints: BoxConstraints(
                  minHeight: math.max(
                    0,
                    window.maxHeight -
                        MediaQuery.paddingOf(context).top -
                        Space.sm,
                  ),
                ),
                child: RoomyColumn(
                  // Cards must not change under the finger that moves them.
                  keepsScale: isArranging,
                  children: [
                    const _Header(),
                    const SizedBox(height: Space.sm),
                    if (hasTimes)
                      const NextPrayerCard()
                    else if (hasPlace)
                      const NoTimesMessage()
                    else
                      const NoLocationMessage(),
                    const SizedBox(height: Space.sm),
                    const DeliveryWarning(),
                    ArrangedCards(hasTimes: hasTimes),
                    if (hasTimes && !isArranging) const SupportCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
    final compass = Icon(
      Icons.explore_outlined,
      color: Hue.orange.of(context).ink,
    );
    return Row(
      spacing: Space.sm,
      children: [
        Expanded(
          child: Tooltip(
            message: l10n.calendar,
            child: Semantics(
              button: true,
              child: InkWell(
                borderRadius: Corners.inner,
                onTap: () => unawaited(context.push('/calendar')),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              hijri == null
                                  ? l10n.calendar
                                  : format.hijri(hijri),
                              style: titleStyle(text.titleLarge),
                            ),
                            Icon(
                              Icons.chevron_right_outlined,
                              color: colors.onSurfaceVariant,
                            ),
                          ],
                        ),
                        Text(
                          format.fullDate(ref.watch(todayProvider)),
                          style: text.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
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
                  onPressed: openQibla,
                  icon: compass,
                  label: Text(l10n.qibla),
                ),
        ),
      ],
    );
  }
}
