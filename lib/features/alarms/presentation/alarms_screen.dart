import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/skeleton.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/alarm_deletion.dart';
import 'package:ascend/features/alarms/presentation/alarm_editor.dart';
import 'package:ascend/features/alarms/presentation/alarm_order_sheet.dart';
import 'package:ascend/features/alarms/presentation/alarm_suggestions.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/alarms/presentation/rings_in.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_scene.dart';
import 'package:ascend/features/prayer_times/presentation/sky_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AlarmsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final saved = ref.watch(alarmsProvider);
    final alarms = _sorted(context, ref);
    return ScrollPage(
      title: l10n.navAlarms,
      actions: [
        if (alarms.length > 1)
          IconButton(
            tooltip: l10n.sortAlarms,
            onPressed: () => unawaited(showAlarmOrderSheet(context)),
            icon: const Icon(Icons.sort_outlined),
          ),
      ],
      floatingActionButton: FloatingActionButton.large(
        tooltip: l10n.newAlarm,
        onPressed: () => unawaited(
          showAlarmEditor(context, ref.read(alarmsProvider.notifier).draft()),
        ),
        child: const Icon(Icons.add_outlined),
      ),
      slivers: [
        const SliverToBoxAdapter(child: _DamagedAlarms()),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: DeliveryWarning(onlyAlarms: true),
          ),
        ),
        if (saved.hasError)
          SliverToBoxAdapter(
            child: EmptyState(
              icon: Icons.error_outline_outlined,
              text: l10n.alarmsNotLoaded,
            ),
          )
        else if (!saved.hasValue)
          const SliverToBoxAdapter(child: Skeleton())
        else if (alarms.isEmpty)
          pageList(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 128),
            children: [
              EmptyState(
                art: const SkyGlyph(SkyMoment.fajr, size: 132),
                text: l10n.noAlarms,
              ),
              const _Suggestions(),
            ],
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 128),
            sliver: SliverList.separated(
              itemCount: alarms.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) => _AlarmTile(
                key: ValueKey(alarms[index].id.value),
                alarm: alarms[index],
              ),
            ),
          ),
      ],
    );
  }

  List<Alarm> _sorted(BuildContext context, WidgetRef ref) {
    final alarms = ref.watch(alarmsProvider).value ?? const [];
    if (alarms.length < 2) return alarms;
    final order = ref.watch(settingsProvider.select((s) => s.alarmOrder));
    final schedule = ref.watch(prayerScheduleProvider);
    // The next one to ring changes as time passes.
    ref.watch(currentMinute);
    final zones = ref.watch(servicesProvider).zones;
    final format = ref.formatter(context);
    return order.sort(
      alarms,
      nextRing: ref.read(alarmsProvider.notifier).nextTrigger,
      wallClock: (at) => zones.wallClock(at, schedule?.place.zoneId ?? 'UTC'),
      name: (alarm) =>
          alarm.label.isEmpty ? format.alarmRule(alarm) : alarm.label,
    );
  }
}

/// Says that some alarms cannot ring, instead of leaving them out silently.
class _DamagedAlarms extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(damagedAlarmsProvider).value?.isEmpty ?? true) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Card(
        color: colors.errorContainer,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.damagedAlarms,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: colors.onErrorContainer),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.onErrorContainer,
                  ),
                  onPressed: () => unawaited(
                    ref.read(alarmsProvider.notifier).deleteDamaged(),
                  ),
                  child: Text(l10n.deleteDamagedAlarms),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ready-made alarms for someone who has none. Each opens in the editor, where
/// it can be changed before it is saved.
class _Suggestions extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final suggestions = alarmSuggestions(
      ref.read(alarmsProvider.notifier).draft(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(
          l10n.suggestions,
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
        ),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final alarm in suggestions)
                ListTile(
                  leading: const IconBadge(Icons.alarm_add_outlined),
                  title: Text(format.alarmRule(alarm)),
                  subtitle: Text(format.repeat(alarm.repeat)),
                  trailing: const Icon(Icons.chevron_right_outlined),
                  onTap: () => unawaited(showAlarmEditor(context, alarm)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AlarmTile extends ConsumerWidget {
  const new({required this.alarm, super.key});
  final Alarm alarm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final controller = ref.read(alarmsProvider.notifier);
    // Watched so the shown time follows settings and the date.
    final schedule = ref.watch(prayerScheduleProvider);
    ref.watch(todayProvider);
    // Switched off, it shows when it would ring.
    final at = controller.nextTrigger(alarm.copyWith(enabled: true));
    final next = alarm.enabled ? at : null;
    // An alarm wears the sky it will ring under.
    final sky = next == null || schedule == null
        ? null
        : Sky.at(schedule, next);
    final color = sky == null
        ? theme.colorScheme.onSurfaceVariant
        : Sky.foreground;
    return ClipRRect(
      borderRadius: Corners.card,
      child: Dismissible(
        key: ValueKey(alarm.id.value),
        background: const _DeleteBackground(AlignmentDirectional.centerStart),
        secondaryBackground: const _DeleteBackground(
          AlignmentDirectional.centerEnd,
        ),
        onDismissed: (_) => deleteAlarm(context, controller, alarm),
        child: Card(
          // Square, so that it meets the red without a gap. The clip around
          // the whole tile rounds its ends.
          shape: const RoundedRectangleBorder(),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              if (next != null && schedule != null)
                Positioned.fill(
                  child: SkyView(schedule: schedule, at: next),
                ),
              // Ripples show over the sky.
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: () => unawaited(showAlarmEditor(context, alarm)),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      20,
                      14,
                      12,
                      14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _AlarmTexts(alarm, at: at, color: color),
                        ),
                        Semantics(
                          label: format.alarmRule(alarm),
                          child: Switch(
                            value: alarm.enabled,
                            activeThumbColor: sky?.top,
                            activeTrackColor: sky == null
                                ? null
                                : Sky.foreground,
                            // Keeps its edge in front of a bright cloud.
                            trackOutlineColor: sky == null
                                ? null
                                : WidgetStatePropertyAll(sky.top),
                            // On the thumb, which has the colour of the sky.
                            thumbIcon: sky == null
                                ? null
                                : const WidgetStatePropertyAll(
                                    Icon(
                                      Icons.check_outlined,
                                      color: Sky.foreground,
                                    ),
                                  ),
                            onChanged: (value) => unawaited(
                              controller.save(alarm.copyWith(enabled: value)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// When an alarm rings, by what rule, and on which days.
class _AlarmTexts extends ConsumerWidget {
  const new(this.alarm, {required this.at, required this.color});

  final Alarm alarm;

  /// When it rings, or would ring if it were switched on.
  final DateTime? at;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final schedule = ref.watch(prayerScheduleProvider);
    final at = this.at;
    final next = alarm.enabled ? at : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (next != null)
          RingsIn(
            next,
            style: theme.textTheme.titleSmall?.copyWith(color: color),
          )
        else if (!alarm.enabled)
          Text(
            context.l10n.off,
            style: theme.textTheme.titleSmall?.copyWith(color: color),
          ),
        FadeSwitcher(
          // As wide as the card, so that only the height
          // ever eases and no letter is cut off.
          child: at != null && schedule != null
              ? SizedBox(
                  key: ValueKey(at),
                  width: double.infinity,
                  child: Text(
                    format.time(at, schedule.place.zoneId),
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w300,
                      fontFeatures: tabularFigures,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        // A clock alarm's rule is the time above.
        if (at == null || alarm.anchor is! ClockAnchor)
          Text(
            format.alarmRule(alarm),
            style: theme.textTheme.titleMedium?.copyWith(color: color),
          ),
        if (alarm.label.isNotEmpty)
          Text(alarm.label, style: TextStyle(color: color)),
        Text(
          format.repeat(alarm.repeat),
          style: theme.textTheme.bodyMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}

/// The red behind an alarm that is swiped away, with its sign where it is
/// uncovered first.
class _DeleteBackground extends StatelessWidget {
  const new(this.alignment);
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ColoredBox(
      color: colors.errorContainer,
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Icon(Icons.delete_outlined, color: colors.onErrorContainer),
        ),
      ),
    );
  }
}
