import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/presentation/silence_tile.dart';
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
          onChanged: (v) => set(dnd.withEnabled(isOn: v)),
        ),
        Text(l10n.dndHint),
        if (dnd.enabled) ...[
          const PermissionList(onlyDoNotDisturb: true),
          SettingsHeading(l10n.defaultForAll),
          for (final (label, value, usual, min, max, change) in [
            (
              l10n.dndStart,
              dnd.startAfter,
              DoNotDisturbSettings.defaultStart,
              0,
              DoNotDisturbSettings.maxStart,
              (int v) => dnd.copyWith(startAfter: v),
            ),
            (
              l10n.dndLength,
              dnd.length,
              DoNotDisturbSettings.defaultLength,
              DoNotDisturbSettings.minLength,
              DoNotDisturbSettings.maxLength,
              (int v) => dnd.copyWith(length: v),
            ),
          ])
            SliderTile(
              label: label,
              value: value.toDouble(),
              format: (v) => format.minutes(v.round()),
              min: min.toDouble(),
              max: max.toDouble(),
              defaultValue: usual.toDouble(),
              onChanged: (v) => set(change(v.round())),
            ),
          Text(l10n.dndTimesHint),
          SettingsHeading(l10n.dndPrayers),
          for (final prayer in Prayer.obligatory) ...[
            SilenceTile(prayer, label: format.prayer(prayer)),
            if (prayer == Prayer.dhuhr && hasJumuah)
              SilenceTile(prayer, isJumuah: true, label: l10n.jumuah),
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
          const SettingsBreak(),
          ChoiceTile<DoNotDisturbExceptions>(
            label: l10n.dndAllows,
            value: dnd.exceptions,
            options: {
              DoNotDisturbExceptions.phone: l10n.dndPriority,
              DoNotDisturbExceptions.alarmsOnly: l10n.dndAlarmsOnly,
            },
            hint: l10n.dndAllowsHint,
            onChanged: (v) => set(dnd.copyWith(exceptions: v)),
          ),
        ],
      ],
    );
  }
}
