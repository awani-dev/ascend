import 'dart:async';

import 'package:ascend/core/controls/setting_row.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/alert_tiles.dart';
import 'package:ascend/features/notifications/presentation/offset_chips.dart';
import 'package:ascend/features/notifications/presentation/reminder_subject.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether, when and how the reminders of [name] arrive. A function that
/// returns rows, as each one is a row of the card.
List<Widget> reminderRows(BuildContext context, WidgetRef ref, String name) {
  final l10n = context.l10n;
  final format = ref.formatter(context);
  final settings = ref.watch(settingsProvider.select((s) => s.notifications));
  final subject = reminderSubject(name, settings, format);
  final rule = subject.rule;
  void set(ReminderRule value) =>
      ref.change((s) => s.copyWith(notifications: subject.change(value)));
  return [
    SettingSwitch(
      title: l10n.enabled,
      subtitle: switch (subject.follows) {
        final follows? when !subject.isOwn => l10n.usesRuleOf(follows),
        _ => null,
      },
      value: rule.enabled,
      onChanged: (isOn) {
        final changed = rule.copyWith(enabled: isOn);
        // Turning it on must give a reminder, even if all were unticked.
        set(
          isOn && changed.triggers.isEmpty
              ? changed.copyWith(atTime: true)
              : changed,
        );
      },
    ),
    if (rule.enabled) ...[
      SettingRow(
        label: l10n.anchor,
        // For one prayer, the reminder before the iqama stands beside it.
        value: reminderSummary(subject, format, hasIqama: name == allPrayers),
        onTap: () =>
            unawaited(showSheet<void>(context, (_) => _WhenSheet(name))),
      ),
      ...alertTiles(
        context,
        ref,
        delivery: rule.delivery,
        vibration: rule.vibration,
        soundId: rule.soundId,
        // Sunrise and the like have no adhan.
        hasAdhan: subject.extra == null,
        onDelivery: (v) => set(rule.copyWith(delivery: v)),
        onVibration: (v) => set(rule.copyWith(vibration: v)),
        onSound: (id) => set(rule.copyWith(soundId: id)),
      ),
    ],
  ];
}

/// Which reminders arrive around one time.
class _WhenSheet extends ConsumerWidget {
  const new(this.name);

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    final subject = reminderSubject(name, settings, ref.formatter(context));
    final rule = subject.rule;
    void set(ReminderRule value) =>
        ref.change((s) => s.copyWith(notifications: subject.change(value)));
    return PartSheet(
      title: '${l10n.anchor} · ${subject.title}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          SettingSwitch(
            title: subject.extra == null ? l10n.atTime : subject.title,
            value: rule.atTime,
            onChanged: (v) => set(rule.copyWith(atTime: v)),
          ),
          OffsetChips(
            label: l10n.before,
            values: rule.before,
            onChanged: (v) => set(rule.copyWith(before: v)),
          ),
          OffsetChips(
            label: l10n.after,
            values: rule.after,
            onChanged: (v) => set(rule.copyWith(after: v)),
          ),
          if (name == allPrayers)
            OffsetChips(
              label: l10n.beforeIqama,
              choices: const [5, 10, 15, 20],
              values: rule.beforeIqama,
              onChanged: (v) => set(rule.copyWith(beforeIqama: v)),
            ),
        ],
      ),
    );
  }
}
