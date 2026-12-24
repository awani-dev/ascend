import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Vibration while counting. Moving the slider gives a pulse of that strength.
class HapticSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final athkar = ref.watch(settingsProvider.select((s) => s.athkar));
    final haptics = athkar.haptics;
    final supported = ref.watch(canVibrateProvider).value ?? true;
    void set(HapticSettings value) => ref.change(
      (s) => s.copyWith(athkar: s.athkar.copyWith(haptics: value)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingSwitch(
          title: l10n.haptics,
          subtitle: supported ? null : l10n.hapticUnsupported,
          value: haptics.enabled && supported,
          onChanged: supported
              ? (v) => set(haptics.copyWith(enabled: v))
              : null,
        ),
        if (haptics.enabled && supported) ...[
          SliderTile(
            label: l10n.hapticStrength,
            value: haptics.intensity.toDouble(),
            format: (v) => v == 0 ? l10n.off : format.percent(v / 100),
            min: 0,
            max: 100,
            step: 5,
            defaultValue: HapticSettings.defaultIntensity.toDouble(),
            onChanged: (v) {
              set(haptics.copyWith(intensity: v.round()));
              ref.read(hapticsProvider).preview(v.round());
            },
          ),
          SettingSwitch(
            title: l10n.hapticMilestones,
            subtitle: l10n.hapticMilestonesHint,
            value: haptics.milestonesOnly,
            onChanged: (v) => set(haptics.copyWith(milestonesOnly: v)),
          ),
          if (ref.watch(servicesProvider).device.isAndroid)
            SettingSwitch(
              title: l10n.hapticFollow,
              subtitle: l10n.hapticFollowHint,
              value: haptics.followSystem,
              onChanged: (v) => set(haptics.copyWith(followSystem: v)),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.hapticHint,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
