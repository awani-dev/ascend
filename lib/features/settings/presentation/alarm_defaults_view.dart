import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/presentation/alarm_test_tile.dart';
import 'package:ascend/features/alarms/presentation/challenge_tile.dart';
import 'package:ascend/features/onboarding_permissions/presentation/permission_list.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:ascend/features/settings/presentation/sound_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AlarmDefaultsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final defaults = ref.watch(settingsProvider.select((s) => s.alarmDefaults));
    final isAndroid = ref.watch(servicesProvider).device.isAndroid;
    void set(AlarmDefaults value) =>
        ref.change((s) => s.copyWith(alarmDefaults: value));
    return SettingsColumn(
      children: [
        Text(
          [
            l10n.alarmDefaultsHint,
            if (isAndroid) l10n.alarmDefaultsShared,
          ].join(' '),
        ),
        SoundTile(
          soundId: defaults.soundId,
          onChanged: (id) => set(defaults.copyWith(soundId: id)),
        ),
        SliderTile(
          label: l10n.snoozeLength,
          value: defaults.snooze.value.toDouble(),
          format: (v) => format.minutes(v.round()),
          min: 1,
          max: 60,
          defaultValue: const AlarmDefaults().snooze.value.toDouble(),
          onChanged: (v) => set(defaults.copyWith(snooze: Minutes(v.round()))),
        ),
        ChallengeTile(
          value: defaults.challenge,
          onChanged: (v) => set(defaults.copyWith(challenge: v)),
        ),
        // iOS plays alarms itself, at its own volume from the first second.
        if (isAndroid) ...[
          VolumeTile(
            label: l10n.alarmVolume,
            hint: format.digits(l10n.volumeHint),
            value: defaults.volume,
            min: AlarmDefaults.minVolume,
            soundId: defaults.soundId,
            onChanged: (v) => set(defaults.copyWith(volume: v)),
          ),
          SliderTile(
            label: l10n.volumeRamp,
            hint: l10n.volumeRampHint,
            value: defaults.rampSeconds.toDouble(),
            format: (v) =>
                v == 0 ? l10n.off : format.digits(l10n.seconds(v.round())),
            min: 0,
            max: 120,
            step: 5,
            defaultValue: const AlarmDefaults().rampSeconds.toDouble(),
            onChanged: (v) => set(defaults.copyWith(rampSeconds: v.round())),
          ),
        ],
        SettingsHeading(l10n.testAlarm),
        const AlarmTestTile(),
        SettingsHeading(l10n.alarmProblems),
        const PermissionList(onlyProblems: true),
      ],
    );
  }
}
