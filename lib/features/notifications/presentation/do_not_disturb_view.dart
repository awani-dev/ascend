import 'dart:async';

import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Silencing the phone during prayer.
class DoNotDisturbView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final dnd = ref.watch(settingsProvider.select((s) => s.doNotDisturb));
    final hasJumuah = ref.watch(
      settingsProvider.select((s) => s.notifications.hasJumuah),
    );
    void set(DoNotDisturbSettings value) =>
        ref.change((s) => s.copyWith(doNotDisturb: value));
    return SettingsColumn(
      children: [
        SettingSwitch(
          title: l10n.dndSwitch,
          value: dnd.enabled,
          onChanged: (v) => set(dnd.copyWith(enabled: v)),
        ),
        Text(l10n.dndHint),
        if (dnd.enabled) ...[
          const PermissionList(onlyDoNotDisturb: true),
          SettingsHeading(l10n.defaultForAll),
          _Minutes(
            label: l10n.dndStart,
            value: dnd.startAfter,
            max: DoNotDisturbSettings.maxStart,
            usual: DoNotDisturbSettings.defaultStart,
            onChanged: (v) => set(dnd.copyWith(startAfter: v)),
          ),
          _Minutes(
            label: l10n.dndLength,
            value: dnd.length,
            min: DoNotDisturbSettings.minLength,
            max: DoNotDisturbSettings.maxLength,
            usual: DoNotDisturbSettings.defaultLength,
            onChanged: (v) => set(dnd.copyWith(length: v)),
          ),
          Text(l10n.dndTimesHint),
          SettingsHeading(l10n.dndPrayers),
          for (final prayer in Prayer.obligatory) ...[
            _SilenceRow(prayer),
            if (prayer == Prayer.dhuhr && hasJumuah)
              const _SilenceRow(Prayer.dhuhr, isJumuah: true),
          ],
          const SettingsBreak(),
          SliderTile(
            label: l10n.dndTarawih,
            hint: l10n.dndTarawihHint,
            value: dnd.tarawihLength.toDouble(),
            format: (v) => v == 0 ? l10n.off : format.minutes(v.round()),
            min: 0,
            max: DoNotDisturbSettings.maxTarawih.toDouble(),
            step: 5,
            defaultValue: 0,
            onChanged: (v) => set(dnd.copyWith(tarawihLength: v.round())),
          ),
          SettingsHeading(l10n.dndAllows),
          ChoiceTile<DoNotDisturbExceptions>(
            label: l10n.dndAllows,
            value: dnd.exceptions,
            options: {
              DoNotDisturbExceptions.phone: l10n.dndPriority,
              DoNotDisturbExceptions.alarmsOnly: l10n.dndAlarmsOnly,
            },
            onChanged: (v) => set(dnd.copyWith(exceptions: v)),
          ),
          Text(l10n.dndAllowsHint),
        ],
      ],
    );
  }
}

class _Minutes extends ConsumerWidget {
  const new({
    required this.label,
    required this.value,
    required this.max,
    required this.usual,
    required this.onChanged,
    this.min = 0,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final int usual;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SliderTile(
    label: label,
    value: value.toDouble(),
    format: (v) => ref.formatter(context).minutes(v.round()),
    min: min.toDouble(),
    max: max.toDouble(),
    defaultValue: usual.toDouble(),
    onChanged: (v) => onChanged(v.round()),
  );
}

/// One prayer, with the time in which the phone is silent for it.
class _SilenceRow extends ConsumerWidget {
  const new(this.prayer, {this.isJumuah = false});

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
    final own = dnd.own[prayer];
    final (start, length) = isJumuah
        ? (dnd.fridayStart, dnd.fridayLength)
        : (own?.start ?? dnd.startAfter, own?.length ?? dnd.length);
    final atSermon = isJumuah && notifications.jumuahAt != null;
    final atIqama =
        !isJumuah &&
        own == null &&
        (notifications.iqamaOffsets.containsKey(prayer) ||
            prayer == Prayer.dhuhr && notifications.dhuhrAt != null);
    final time = format.minutes(length);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(isJumuah ? l10n.jumuah : format.prayer(prayer)),
      subtitle: Text(
        !(isJumuah ? dnd.silencesJumuah : dnd.prayers.contains(prayer))
            ? l10n.off
            : atSermon
            ? l10n.dndFromSermon(time)
            : atIqama
            ? l10n.dndFromIqama(time)
            : start == 0
            ? l10n.dndFromAdhan(time)
            : l10n.dndAfterAdhan(format.minutes(start), time),
      ),
      trailing: choiceIcon,
      onTap: () => unawaited(
        showSheet<void>(
          context,
          (_) => _SilenceSheet(prayer, isJumuah: isJumuah),
          isOverTabs: true,
        ),
      ),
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
    final dnd = ref.watch(settingsProvider.select((s) => s.doNotDisturb));
    final hasSermon = ref.watch(
      settingsProvider.select((s) => s.notifications.jumuahAt != null),
    );
    void set(DoNotDisturbSettings value) =>
        ref.change((s) => s.copyWith(doNotDisturb: value));
    final own = dnd.own[prayer];
    final (:start, :length) = isJumuah
        ? (start: dnd.fridayStart, length: dnd.fridayLength)
        : own ?? (start: dnd.startAfter, length: dnd.length);
    void setTimes(SilenceTimes times) => set(
      isJumuah
          ? dnd.copyWith(fridayStart: times.start, fridayLength: times.length)
          : dnd.copyWith(own: {...dnd.own, prayer: times}),
    );
    final isOn = isJumuah ? dnd.silencesJumuah : dnd.prayers.contains(prayer);
    return SheetBody(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(
            isJumuah ? l10n.jumuah : ref.formatter(context).prayer(prayer),
          ),
          SettingSwitch(
            title: l10n.dndSwitch,
            value: isOn,
            onChanged: (on) => set(
              isJumuah
                  ? dnd.copyWith(silencesJumuah: on)
                  : dnd.copyWith(
                      prayers: on
                          ? {...dnd.prayers, prayer}
                          : dnd.prayers.difference({prayer}),
                    ),
            ),
          ),
          if (isOn) ...[
            if (!(isJumuah && hasSermon))
              _Minutes(
                label: l10n.dndStart,
                value: start,
                max: DoNotDisturbSettings.maxStart,
                usual: isJumuah ? 0 : dnd.startAfter,
                onChanged: (v) => setTimes((start: v, length: length)),
              ),
            _Minutes(
              label: l10n.dndLength,
              value: length,
              min: DoNotDisturbSettings.minLength,
              max: DoNotDisturbSettings.maxLength,
              usual: isJumuah
                  ? DoNotDisturbSettings.defaultFridayLength
                  : dnd.length,
              onChanged: (v) => setTimes((start: start, length: v)),
            ),
            if (!isJumuah && own != null)
              TextButton(
                onPressed: () =>
                    set(dnd.copyWith(own: {...dnd.own}..remove(prayer))),
                child: Text(l10n.useRuleOf(l10n.defaultForAll)),
              ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
  }
}
