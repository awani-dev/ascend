import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/moment_icon.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shown only while the phone keeps reminders or alarms from arriving, with
/// the way to fix it.
class BlockedWarning extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<BlockedWarning> createState() => _BlockedWarningState();
}

class _BlockedWarningState extends ConsumerState<BlockedWarning> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // It may have been fixed, or blocked, in the phone's settings.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(deviceStatusProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = ref.watch(deviceStatusProvider).value;
    final hasReminders = ref.watch(
      settingsProvider.select((s) => s.notifications.enabled),
    );
    final hasAlarms =
        ref.watch(alarmsProvider).value?.any((alarm) => alarm.enabled) ?? false;
    final isAndroid = ref.watch(servicesProvider).device.isAndroid;
    final (icon, text) = switch (status) {
      final s? when !s.notifications => (
        Icons.notifications_off_outlined,
        l10n.notificationsBlocked,
      ),
      final s? when isAndroid && !s.exactAlarms => (
        Icons.alarm_off_outlined,
        l10n.permissionExactWhy,
      ),
      _ => (null, ''),
    };
    if (icon == null || !(hasReminders || hasAlarms)) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: colors.errorContainer,
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          textColor: colors.onErrorContainer,
          iconColor: colors.onErrorContainer,
          leading: Icon(icon),
          title: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          trailing: const Icon(Icons.chevron_right_outlined),
          onTap: () async {
            await context.push('/reliability');
            if (mounted) ref.invalidate(deviceStatusProvider);
          },
        ),
      ),
    );
  }
}

/// The dhikr counter, and beside it the athkar of the morning or the evening
/// while their time lasts.
class DhikrButtons extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final due = ref.watch(activeAthkarProvider)?.period;
    // The counter opens with the dhikr that was used last.
    final last = ref.watch(tasbeehProvider.select((t) => t.value?.current));
    final buttons = [
      if (due case final period?)
        (
          icon: DayMoment.ofPrayer(switch (period) {
            AthkarPeriod.morning => Prayer.sunrise,
            AthkarPeriod.evening => Prayer.maghrib,
          }).icon,
          label: switch (period) {
            AthkarPeriod.morning => l10n.morningAthkar,
            AthkarPeriod.evening => l10n.eveningAthkar,
          },
          isDue: true,
          route: '/read-athkar/${period.categoryId}',
        ),
      (
        icon: const Icon(Icons.touch_app_outlined),
        label: l10n.tasbeeh,
        isDue: false,
        route: last == null ? '/tasbeeh' : '/tasbeeh/${last.id}',
      ),
    ];
    // One button is a line of its own, and large words need the whole width.
    final isWide =
        buttons.length > 1 &&
        MediaQuery.textScalerOf(context).scale(14) <= 14 * 1.3;
    final children = [
      for (final button in buttons)
        _DhikrButton(
          icon: button.icon,
          label: button.label,
          isDue: button.isDue,
          isTall: isWide,
          onTap: () => unawaited(context.push(button.route)),
        ),
    ];
    return isWide
        ? IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [for (final child in children) Expanded(child: child)],
            ),
          )
        : Column(spacing: 8, children: children);
  }
}

class _DhikrButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.isDue,
    required this.isTall,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final bool isDue;

  /// The icon stands above the label, or else beside it.
  final bool isTall;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isDue ? colors.onPrimaryContainer : colors.onSurface;
    final image = IconTheme.merge(
      data: IconThemeData(size: 26, color: color),
      child: icon,
    );
    final text = Text(
      label,
      textAlign: isTall ? TextAlign.center : null,
      style: theme.textTheme.labelLarge?.copyWith(color: color),
    );
    return Semantics(
      button: true,
      selected: isDue,
      child: Card(
        color: isDue ? colors.primaryContainer : null,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isTall ? 6 : 16,
              vertical: 12,
            ),
            child: isTall
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 6,
                    children: [image, text],
                  )
                : Row(
                    spacing: 16,
                    children: [
                      image,
                      Expanded(child: text),
                    ],
                  ),
          ),
        ),
      ),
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
                    style: context
                        .titleFont(text.headlineSmall)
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
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                    ),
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
class NoLocation extends StatelessWidget {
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
class NoTimes extends ConsumerWidget {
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
