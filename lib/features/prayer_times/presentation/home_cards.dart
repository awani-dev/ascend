import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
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

/// Morning or evening athkar while it is their time, beside the tasbeeh. Large
/// text puts one above the other.
class DhikrTiles extends ConsumerWidget {
  const new({super.key});

  /// The narrowest pair that keeps its words whole.
  static const _pairWidth = 312.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final window = ref.watch(activeAthkarProvider);
    // The counter opens with the dhikr that was used last.
    final item = ref.watch(tasbeehProvider.select((t) => t.value?.current));
    final tasbeeh = _Tile(
      icon: const Icon(Icons.touch_app_outlined, size: 22),
      label: l10n.tasbeeh,
      onTap: () => unawaited(
        context.push(item == null ? '/tasbeeh' : '/tasbeeh/${item.id}'),
      ),
    );
    if (window == null) return tasbeeh;
    final (moment, title) = switch (window.period) {
      AthkarPeriod.morning => (SkyMoment.sunrise, l10n.morningAthkar),
      AthkarPeriod.evening => (SkyMoment.maghrib, l10n.eveningAthkar),
    };
    final athkar = _Tile(
      icon: SkyGlyph(moment, size: 32),
      label: title,
      onTap: () =>
          unawaited(context.push('/read-athkar/${window.period.categoryId}')),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final needed = MediaQuery.textScalerOf(context).scale(_pairWidth);
        if (constraints.maxWidth < needed) {
          return Column(spacing: 12, children: [athkar, tasbeeh]);
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Expanded(flex: 3, child: athkar),
              Expanded(flex: 2, child: tasbeeh),
            ],
          ),
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onTap});

  final Widget icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            spacing: 10,
            children: [
              icon,
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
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
