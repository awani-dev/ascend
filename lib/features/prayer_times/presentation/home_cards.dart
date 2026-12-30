import 'dart:async';

import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/athkar_providers.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The athkar after prayer, or of the morning or evening, while their time
/// lasts and until they are said. Otherwise the dhikr counter, with the dhikr
/// it goes on with.
class DhikrTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final due = ref.watch(dueAthkarProvider);
    if (due == null) {
      final counts = ref.watch(tasbeehProvider).value;
      return HomeTile(
        icon: const Icon(Icons.touch_app_outlined),
        title: l10n.tasbeeh,
        detail: tasbeehName(context, counts?.current ?? tasbeehList.first),
        onTap: () => openCounter(context, counts),
      );
    }
    final zone = ref.watch(prayerScheduleProvider)?.place.zoneId;
    final (icon, title) = switch (due.categoryId) {
      AthkarCategory.morningId => (
        DayMoment.ofPrayer(Prayer.sunrise).icon,
        l10n.morningAthkar,
      ),
      AthkarCategory.eveningId => (
        DayMoment.ofPrayer(Prayer.maghrib).icon,
        l10n.eveningAthkar,
      ),
      _ => (const DrawnIcon(Glyph.heart), l10n.afterPrayerAthkar),
    };
    return NowCard(
      icon: icon,
      title: title,
      detail: zone == null
          ? null
          : l10n.untilTime(ref.formatter(context).time(due.end, zone)),
      trailing: const Icon(Icons.chevron_right_outlined),
      onTap: () => unawaited(context.push('/read-athkar/${due.categoryId}')),
    );
  }
}

/// The sky with a message and one button, where the countdown would be.
class SkyMessage extends StatelessWidget {
  const new({
    required this.bar,
    required this.icon,
    required this.title,
    required this.button,
    required this.onPressed,
    this.detail,
    super.key,
  });

  /// The buttons at the top of the sky.
  final Widget bar;
  final IconData icon;
  final String title;
  final String? detail;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(gradient: Sky.night.gradient),
      child: Column(
        children: [
          bar,
          ReadableWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
              child: Column(
                children: [
                  Icon(icon, size: 56, color: Sky.foreground),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: titleStyle(text.headlineSmall)
                        ?.copyWith(color: Sky.foreground),
                  ),
                  if (detail != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      detail!,
                      textAlign: TextAlign.center,
                      style: text.bodyLarge?.copyWith(color: Sky.foreground),
                    ),
                  ],
                  const SizedBox(height: 28),
                  FilledButton(
                    style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
                    onPressed: onPressed,
                    child: Text(button),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Before there is a city: why it is needed and how to choose it.
class NoLocationMessage extends StatelessWidget {
  const new({required this.bar, super.key});
  final Widget bar;

  @override
  Widget build(BuildContext context) => SkyMessage(
    bar: bar,
    icon: Icons.add_location_alt_outlined,
    title: context.l10n.locationNeeded,
    detail: context.l10n.locationReason,
    button: context.l10n.chooseLocation,
    onPressed: () => unawaited(context.push('/location')),
  );
}

/// On polar days without a sunrise or sunset. Another rule for high latitudes
/// is offered only where it could help: the automatic one already finds the
/// most days.
class NoTimesMessage extends ConsumerWidget {
  const new({required this.bar, super.key});
  final Widget bar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canHelp = switch (ref.watch(
      settingsProvider.select((s) => s.calculation.highLatitude),
    )) {
      HighLatitudeMode.middleOfNight || HighLatitudeMode.twilightAngle => true,
      HighLatitudeMode.automatic || HighLatitudeMode.seventhOfNight => false,
    };
    return SkyMessage(
      bar: bar,
      icon: Icons.schedule_outlined,
      title: l10n.timesUnavailable,
      detail: canHelp ? l10n.highLatitudeHint : null,
      button: canHelp ? l10n.openCalculation : l10n.chooseLocation,
      onPressed: () => unawaited(
        context.push(canHelp ? '/section/calculation' : '/location'),
      ),
    );
  }
}
