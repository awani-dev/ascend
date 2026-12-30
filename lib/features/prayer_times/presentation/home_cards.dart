import 'dart:async';

import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/athkar_providers.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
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
        hue: Hue.teal,
        title: l10n.tasbeeh,
        detail: tasbeehName(context, counts?.current ?? tasbeehList.first),
        onTap: () => openCounter(context, counts),
      );
    }
    final zone = ref.watch(prayerScheduleProvider)?.place.zoneId;
    final (icon, hue, title) = switch (due.categoryId) {
      AthkarCategory.morningId => (
        DayMoment.sunrise.icon,
        DayMoment.sunrise.hue,
        l10n.morningAthkar,
      ),
      AthkarCategory.eveningId => (
        DayMoment.maghrib.icon,
        DayMoment.maghrib.hue,
        l10n.eveningAthkar,
      ),
      _ => (const DrawnIcon(Glyph.heart), Hue.rose, l10n.afterPrayerAthkar),
    };
    return NowCard(
      icon: icon,
      hue: hue,
      title: title,
      detail: zone == null
          ? null
          : l10n.untilTime(ref.formatter(context).time(due.end, zone)),
      trailing: const Icon(Icons.chevron_right_outlined),
      onTap: () => unawaited(context.push('/read-athkar/${due.categoryId}')),
    );
  }
}

/// A message with one button, where the next prayer would be.
class HomeMessage extends StatelessWidget {
  const new({
    required this.icon,
    required this.hue,
    required this.title,
    required this.button,
    required this.onPressed,
    this.detail,
    super.key,
  });

  final IconData icon;
  final Hue hue;
  final String title;
  final String? detail;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: hue.of(context).ink),
            const SizedBox(height: Space.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: titleStyle(text.headlineSmall),
            ),
            if (detail != null) ...[
              const SizedBox(height: Space.md),
              Text(detail!, textAlign: TextAlign.center, style: text.bodyLarge),
            ],
            const SizedBox(height: Space.xl),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
              onPressed: onPressed,
              child: Text(button),
            ),
          ],
        ),
      ),
    );
  }
}

/// Before there is a city: why it is needed and how to choose it.
class NoLocationMessage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => HomeMessage(
    icon: Icons.add_location_alt_outlined,
    hue: Hue.rose,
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
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canHelp = switch (ref.watch(
      settingsProvider.select((s) => s.calculation.highLatitude),
    )) {
      HighLatitudeMode.middleOfNight || HighLatitudeMode.twilightAngle => true,
      HighLatitudeMode.automatic || HighLatitudeMode.seventhOfNight => false,
    };
    return HomeMessage(
      icon: Icons.schedule_outlined,
      hue: Hue.teal,
      title: l10n.timesUnavailable,
      detail: canHelp ? l10n.highLatitudeHint : null,
      button: canHelp ? l10n.openCalculation : l10n.chooseLocation,
      onPressed: () => unawaited(
        context.push(canHelp ? '/section/calculation' : '/location'),
      ),
    );
  }
}
