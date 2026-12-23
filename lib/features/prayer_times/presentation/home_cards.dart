import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_card.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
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
/// text or a narrow screen puts one above the other.
class DhikrTiles extends ConsumerWidget {
  const new({super.key});

  /// The narrowest tile that keeps its words whole.
  static const _tileWidth = 156.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final window = ref.watch(activeAthkarProvider);
    if (window == null) return const TasbeehCard();
    final athkar = FadeSwitcher(
      child: _AthkarTile(key: ValueKey(window.period), window: window),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final needed = MediaQuery.textScalerOf(context).scale(_tileWidth);
        if ((constraints.maxWidth - 12) / 2 < needed) {
          return Column(spacing: 12, children: [athkar, const TasbeehCard()]);
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Expanded(child: athkar),
              const Expanded(child: TasbeehCard(isTile: true)),
            ],
          ),
        );
      },
    );
  }
}

class _AthkarTile extends ConsumerWidget {
  const new({required this.window, super.key});
  final AthkarWindow window;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final zone = ref.watch(scheduleProvider)?.place.zoneId;
    if (zone == null) return const SizedBox.shrink();
    final (moment, title) = switch (window.period) {
      AthkarPeriod.morning => (SkyMoment.sunrise, l10n.morningAthkar),
      AthkarPeriod.evening => (SkyMoment.maghrib, l10n.eveningAthkar),
    };
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            unawaited(context.push('/read-athkar/${window.period.categoryId}')),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              SkyGlyph(moment, size: 40),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    Text(
                      l10n.untilTime(
                        ref.formatter(context).time(window.end, zone),
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What home shows before there is a city: why it is needed, one button, and
/// what works without it.
class NoLocation extends StatelessWidget {
  const new({required this.bar, super.key});

  /// The buttons at the top of the sky.
  final Widget bar;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      child: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(gradient: Sky.night.gradient),
            child: Column(
              children: [
                bar,
                ReadableWidth(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.add_location_alt_outlined,
                          size: 56,
                          color: Sky.foreground,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          l10n.locationNeeded,
                          textAlign: TextAlign.center,
                          style: context
                              .titleFont(text.headlineSmall)
                              ?.copyWith(color: Sky.foreground),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.locationReason,
                          textAlign: TextAlign.center,
                          style: text.bodyLarge?.copyWith(
                            color: Sky.foreground,
                          ),
                        ),
                        const SizedBox(height: 28),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(double.infinity, 52),
                          ),
                          onPressed: () => unawaited(context.push('/location')),
                          child: Text(l10n.chooseLocation),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const ReadableWidth(
            child: Padding(padding: EdgeInsets.all(16), child: TasbeehCard()),
          ),
        ],
      ),
    );
  }
}
