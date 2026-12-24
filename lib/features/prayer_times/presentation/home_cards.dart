import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/count_button.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shown only while something keeps reminders or alarms from arriving, with
/// the way to fix it.
class DeliveryWarning extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DeliveryWarning> createState() => _DeliveryWarningState();
}

class _DeliveryWarningState extends ConsumerState<DeliveryWarning> {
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
    final hasFailed = ref.watch(planFailedProvider);
    final (icon, text) = switch (status) {
      _ when hasFailed => (Icons.sync_problem_outlined, l10n.planFailed),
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
    if (icon == null || !(hasFailed || hasReminders || hasAlarms)) {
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
          subtitle: hasFailed ? Text(l10n.planFailedHint) : null,
          trailing: Icon(
            hasFailed ? Icons.refresh_outlined : Icons.chevron_right_outlined,
          ),
          onTap: () async {
            if (hasFailed) {
              await ref.read(replanProvider.notifier).runNow();
              return;
            }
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
    final due = ref.watch(activeAthkarProvider);
    final zone = ref.watch(prayerScheduleProvider)?.place.zoneId;
    // The counter opens with the dhikr that was used last.
    final counts = ref.watch(tasbeehProvider).value;
    final last = counts?.current;
    final buttons = [
      if (due case (:final period, :final end, day: _, start: _))
        (
          icon: DayMoment.ofPrayer(switch (period) {
            AthkarPeriod.morning => Prayer.sunrise,
            AthkarPeriod.evening => Prayer.maghrib,
          }).icon,
          label: switch (period) {
            AthkarPeriod.morning => l10n.morningAthkar,
            AthkarPeriod.evening => l10n.eveningAthkar,
          },
          detail: zone == null
              ? null
              : l10n.untilTime(ref.formatter(context).time(end, zone)),
          phraseFractions: const <double>[],
          isDue: true,
          route: '/read-athkar/${period.categoryId}',
        ),
      (
        icon: const Icon(Icons.touch_app_outlined),
        label: l10n.tasbeeh,
        detail: last == null ? null : tasbeehName(context, last),
        // An empty line would only be a decoration.
        phraseFractions: last == null || counts!.of(last) == 0
            ? const <double>[]
            : counts.phraseFractions(last),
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
          detail: button.detail,
          phraseFractions: button.phraseFractions,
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

/// A card with a round key on it, which gives way under the finger as the
/// counter itself does.
class _DhikrButton extends StatefulWidget {
  const new({
    required this.icon,
    required this.label,
    required this.detail,
    required this.phraseFractions,
    required this.isDue,
    required this.isTall,
    required this.onTap,
  });

  final Widget icon;
  final String label;
  final String? detail;

  /// How far each phrase of the round is. Empty when nothing is under way.
  final List<double> phraseFractions;
  final bool isDue;

  /// The key stands above the words, or else beside them.
  final bool isTall;
  final VoidCallback onTap;

  @override
  State<_DhikrButton> createState() => _DhikrButtonState();
}

class _DhikrButtonState extends State<_DhikrButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final _DhikrButton(:label, :detail, :phraseFractions, :isDue, :isTall) =
        widget;
    final key = AnimatedScale(
      scale: _isPressed ? 0.88 : 1,
      duration: Motion.of(context, Motion.short),
      curve: Motion.curve,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDue ? colors.primary : colors.primaryContainer,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: IconTheme.merge(
          data: IconThemeData(
            size: 24,
            color: isDue ? colors.onPrimary : colors.onPrimaryContainer,
          ),
          child: widget.icon,
        ),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.titleMedium?.copyWith(
            color: isDue ? colors.onPrimaryContainer : colors.onSurface,
          ),
        ),
        if (detail != null)
          Text(
            detail,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDue
                  ? colors.onPrimaryContainer
                  : colors.onSurfaceVariant,
            ),
          ),
      ],
    );
    return Semantics(
      button: true,
      selected: isDue,
      child: Card(
        color: isDue ? colors.primaryContainer : null,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onHighlightChanged: (on) => setState(() => _isPressed = on),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: isTall ? 14 : 10,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isTall) ...[
                  key,
                  const SizedBox(height: 10),
                  words,
                ] else
                  Row(
                    spacing: 14,
                    children: [
                      key,
                      Expanded(child: words),
                      Icon(
                        Icons.chevron_right_outlined,
                        color: isDue
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                if (phraseFractions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  CountBar(phraseFractions),
                ],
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
