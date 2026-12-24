import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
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
    void set(DoNotDisturbSettings value) =>
        ref.change((s) => s.copyWith(doNotDisturb: value));
    Widget minutes(
      String label,
      int value, {
      required int min,
      required int max,
      required int normal,
      required DoNotDisturbSettings Function(int) change,
    }) => SliderTile(
      label: label,
      value: value.toDouble(),
      format: (v) => format.minutes(v.round()),
      min: min.toDouble(),
      max: max.toDouble(),
      defaultValue: normal.toDouble(),
      onChanged: (v) => set(change(v.round())),
    );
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
          SettingsHeading(l10n.dndPrayers),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final prayer in Prayer.obligatory)
                  FilterChip(
                    label: Text(format.prayer(prayer)),
                    selected: dnd.prayers.contains(prayer),
                    onSelected: (on) => set(
                      dnd.copyWith(
                        prayers: on
                            ? {...dnd.prayers, prayer}
                            : dnd.prayers.difference({prayer}),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SettingsHeading(l10n.dndTimes),
          minutes(
            l10n.dndStart,
            dnd.startAfter,
            min: 0,
            max: DoNotDisturbSettings.maxStart,
            normal: DoNotDisturbSettings.defaultStart,
            change: (v) => dnd.copyWith(startAfter: v),
          ),
          minutes(
            l10n.dndLength,
            dnd.length,
            min: DoNotDisturbSettings.minLength,
            max: DoNotDisturbSettings.maxLength,
            normal: DoNotDisturbSettings.defaultLength,
            change: (v) => dnd.copyWith(length: v),
          ),
          minutes(
            l10n.dndFriday,
            dnd.fridayLength,
            min: DoNotDisturbSettings.minLength,
            max: DoNotDisturbSettings.maxLength,
            normal: DoNotDisturbSettings.defaultFridayLength,
            change: (v) => dnd.copyWith(fridayLength: v),
          ),
          Text(l10n.dndTimesHint),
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
