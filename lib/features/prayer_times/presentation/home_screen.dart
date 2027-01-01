import 'dart:async';

import 'package:ascend/core/hues.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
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
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          Space.lg,
          MediaQuery.paddingOf(context).top,
          Space.lg,
          Space.lg,
        ),
        child: ReadableWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
              if (hasTimes) ...[
                const DayTimes(),
                const SizedBox(height: Space.sm),
                const DayPartCard(),
                const SizedBox(height: Space.sm),
                const SupportCard(),
              ],
            ],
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
