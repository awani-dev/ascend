import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/format.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/alert_tiles.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/presentation/number_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A rule for reminders, by the name in the address of its page: `all`, a
/// prayer, `jumuah`, or `at-` and another time.
typedef _Named = ({
  String title,
  ReminderRule rule,

  /// What it follows until it has a rule of its own.
  String? follows,
  bool isOwn,

  /// Null goes back to what it follows.
  NotificationSettings Function(ReminderRule?) change,
});

List<String> get reminderRuleNames => [
  'all',
  for (final prayer in Prayer.obligatory) prayer.name,
  'jumuah',
  for (final time in ExtraTime.values) 'at-${time.name}',
];

_Named _named(String name, NotificationSettings settings, Formatter format) {
  if (name == 'jumuah') {
    return (
      title: format.l10n.jumuah,
      rule: settings.jumuahRule ?? settings.ruleFor(Prayer.dhuhr),
      follows: format.prayer(Prayer.dhuhr),
      isOwn: settings.jumuahRule != null,
      change: (rule) => settings.copyWith(jumuahRule: () => rule),
    );
  }
  if (Prayer.values.asNameMap()[name] case final prayer?) {
    return (
      title: format.prayer(prayer),
      rule: settings.ruleFor(prayer),
      follows: format.l10n.defaultForAll,
      isOwn: settings.overrides.containsKey(prayer),
      change: (rule) => settings.copyWith(
        overrides: {
          for (final e in settings.overrides.entries)
            if (e.key != prayer) e.key: e.value,
          prayer: ?rule,
        },
      ),
    );
  }
  for (final time in ExtraTime.values) {
    if (name == 'at-${time.name}') {
      return (
        title: format.extra(time),
        rule: settings.extraRule(time),
        follows: null,
        isOwn: true,
        change: (rule) =>
            settings.copyWith(extras: {...settings.extras, time: ?rule}),
      );
    }
  }
  return (
    title: format.l10n.defaultForAll,
    rule: settings.defaults,
    follows: null,
    isOwn: true,
    change: (rule) => settings.copyWith(defaults: rule),
  );
}

/// When a reminder arrives, in one row that leads to its page.
class ReminderRuleTile extends ConsumerWidget {
  const new(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    final (:title, :rule, :follows, :isOwn, change: _) = _named(
      name,
      settings,
      format,
    );
    String minutes(int count) => format.digits(l10n.minutesShort(count));
    final summary = [
      if (!rule.enabled)
        l10n.off
      else ...[
        for (final m in rule.before.toList()..sort((a, b) => b - a))
          l10n.offsetBefore(minutes(m)),
        if (rule.atTime && name.startsWith('at-'))
          title
        else if (rule.atTime)
          l10n.atTime,
        for (final m in rule.after.toList()..sort())
          l10n.offsetAfter(minutes(m)),
      ],
    ].join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(isOwn ? summary : l10n.usesRuleOf(follows!)),
      trailing: const Icon(Icons.chevron_right_outlined),
      onTap: () => unawaited(context.push('/reminder/$name')),
    );
  }
}

/// When one reminder arrives and how it alerts.
class ReminderRuleScreen extends ConsumerWidget {
  const new(this.name, {super.key});
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    final (:title, :rule, :follows, :isOwn, :change) = _named(
      name,
      settings,
      ref.formatter(context),
    );
    void set(ReminderRule? value) =>
        ref.change((s) => s.copyWith(notifications: change(value)));
    // Sunrise and the like name the moment themselves, and have no adhan.
    final isPrayer = !name.startsWith('at-');
    return ScrollPage(
      title: title,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverToBoxAdapter(
            child: SettingsColumn(
              children: [
                SettingSwitch(
                  title: l10n.enabled,
                  value: rule.enabled,
                  onChanged: (v) => set(rule.copyWith(enabled: v)),
                ),
                if (rule.enabled) ...[
                  SettingsHeading(l10n.before),
                  _Offsets(
                    label: l10n.before,
                    values: rule.before,
                    onChanged: (v) => set(rule.copyWith(before: v)),
                  ),
                  const SettingsBreak(),
                  SettingSwitch(
                    title: isPrayer ? l10n.atTime : title,
                    value: rule.atTime,
                    onChanged: (v) => set(rule.copyWith(atTime: v)),
                  ),
                  SettingsHeading(l10n.after),
                  _Offsets(
                    label: l10n.after,
                    values: rule.after,
                    onChanged: (v) => set(rule.copyWith(after: v)),
                  ),
                  const SettingsBreak(),
                  AlertTiles(
                    delivery: rule.delivery,
                    vibration: rule.vibration,
                    soundId: rule.soundId,
                    hasAdhan: isPrayer,
                    onDelivery: (v) => set(rule.copyWith(delivery: v)),
                    onVibration: (v) => set(rule.copyWith(vibration: v)),
                    onSound: (id) => set(rule.copyWith(soundId: id)),
                  ),
                ],
                if (follows != null && isOwn) ...[
                  const SettingsBreak(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.useRuleOf(follows)),
                    trailing: const Icon(Icons.restart_alt_outlined),
                    onTap: () => set(null),
                  ),
                ] else if (follows != null)
                  Text(l10n.usesRuleOf(follows)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Offsets extends ConsumerWidget {
  const new({
    required this.label,
    required this.values,
    required this.onChanged,
  });

  static const _choices = [5, 10, 15, 20, 30, 45, 60];

  final String label;
  final Set<int> values;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final minutes in {..._choices, ...values}.toList()..sort())
              FilterChip(
                label: Text(format.minutes(minutes)),
                selected: values.contains(minutes),
                onSelected: (on) => onChanged(
                  on ? {...values, minutes} : values.difference({minutes}),
                ),
              ),
            ActionChip(
              avatar: const Icon(Icons.add_outlined),
              label: Text(context.l10n.custom),
              onPressed: () async {
                final minutes = await askNumber(
                  context,
                  title: label,
                  unit: context.l10n.minutesUnit,
                  value: 25,
                  min: 1,
                  max: ReminderRule.maxOffset,
                );
                if (minutes != null) onChanged({...values, minutes});
              },
            ),
          ],
        ),
      ],
    );
  }
}
