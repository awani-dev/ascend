import 'dart:async';

import 'package:ascend/core/controls/choice_chips.dart';
import 'package:ascend/core/controls/number_tiles.dart';
import 'package:ascend/core/controls/setting_row.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// When [prayer] silences the phone, in one row that opens the choice.
class SilenceTile extends ConsumerWidget {
  const new(this.prayer, {this.isJumuah = false, this.label, super.key});

  final Prayer prayer;
  final bool isJumuah;

  /// The name of the prayer, where several stand below each other.
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final dnd = ref.watch(settingsProvider.select((s) => s.doNotDisturb));
    final notifications = ref.watch(
      settingsProvider.select((s) => s.notifications),
    );
    final own = dnd.own[prayer];
    final (start, length) = isJumuah
        ? (dnd.fridayStart, dnd.fridayLength)
        : (own?.start ?? dnd.startAfter, own?.length ?? dnd.length);
    final time = format.minutes(length);
    final row = SettingRow(
      label: label ?? l10n.dnd,
      value: !dnd.silences(prayer, isJumuah: isJumuah)
          ? l10n.off
          : isJumuah && notifications.jumuahAt != null
          ? l10n.dndFromSermon(time)
          : !isJumuah && own?.start == null && notifications.hasIqama(prayer)
          ? l10n.dndFromIqama(time)
          : start == 0
          ? l10n.dndFromAdhan(time)
          : l10n.dndAfterAdhan(format.minutes(start), time),
      onTap: () => unawaited(
        showSheet<void>(
          context,
          (_) => _SilenceSheet(prayer, isJumuah: isJumuah),
        ),
      ),
    );
    if (label != null || !dnd.silences(prayer, isJumuah: isJumuah)) return row;
    return Column(
      children: [
        row,
        const PermissionList(onlyDoNotDisturb: true, onlyProblems: true),
      ],
    );
  }
}

/// Whether and when one prayer silences the phone.
class _SilenceSheet extends ConsumerWidget {
  const new(this.prayer, {required this.isJumuah});

  final Prayer prayer;
  final bool isJumuah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final dnd = ref.watch(settingsProvider.select((s) => s.doNotDisturb));
    final notifications = ref.watch(
      settingsProvider.select((s) => s.notifications),
    );
    void set(DoNotDisturbSettings value) =>
        ref.change((s) => s.copyWith(doNotDisturb: value));
    final own = dnd.own[prayer];
    final (:start, :length) = isJumuah
        ? (start: dnd.fridayStart, length: dnd.fridayLength)
        : own ?? (start: null, length: dnd.length);
    void setTimes(SilenceTimes times) => set(
      isJumuah
          ? dnd.copyWith(fridayStart: times.start, fridayLength: times.length)
          : dnd.copyWith(own: {...dnd.own, prayer: times}),
    );
    final hasIqama = !isJumuah && notifications.hasIqama(prayer);
    // Where the mosque has a time, that is when it begins.
    final followsMosque = isJumuah
        ? notifications.jumuahAt != null
        : hasIqama && start == null;
    return PartSheet(
      title: [
        l10n.dnd,
        if (isJumuah) l10n.jumuah else format.prayer(prayer),
      ].join(' · '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SettingSwitch(
            title: l10n.dndSwitch,
            value: dnd.silences(prayer, isJumuah: isJumuah),
            onChanged: (isOn) =>
                set(dnd.withSilence(prayer, isJumuah: isJumuah, isOn: isOn)),
          ),
          if (dnd.silences(prayer, isJumuah: isJumuah)) ...[
            const PermissionList(onlyDoNotDisturb: true, onlyProblems: true),
            const SizedBox(height: Space.sm),
            if (hasIqama) ...[
              ChoiceChips(
                {true: l10n.atIqama, false: l10n.afterAdhan},
                chosen: followsMosque,
                onChosen: (follows) => setTimes((
                  start: follows ? null : start ?? dnd.startAfter,
                  length: length,
                )),
              ),
              const SizedBox(height: Space.lg),
            ],
            if (!followsMosque) ...[
              NumberTiles(
                label: l10n.dndStart,
                values: const [0, 5, 10, 15, 20],
                value: start ?? dnd.startAfter,
                min: 0,
                max: DoNotDisturbSettings.maxStart,
                text: format.minutes,
                short: format.shortDuration,
                onChanged: (v) => setTimes((start: v, length: length)),
              ),
              const SizedBox(height: Space.lg),
            ],
            NumberTiles(
              label: l10n.dndLength,
              values: isJumuah
                  ? const [30, 45, 60, 75, 90]
                  : const [10, 15, 20, 30, 45],
              value: length,
              min: DoNotDisturbSettings.minLength,
              max: DoNotDisturbSettings.maxLength,
              text: format.minutes,
              short: format.shortDuration,
              onChanged: (v) => setTimes((start: start, length: v)),
            ),
            if (own != null && !isJumuah)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () =>
                      set(dnd.copyWith(own: {...dnd.own}..remove(prayer))),
                  child: Text(l10n.useRuleOf(l10n.defaultForAll)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
