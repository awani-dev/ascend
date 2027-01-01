import 'dart:async';

import 'package:ascend/core/controls/setting_row.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/settings/presentation/sound_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How a reminder gets attention: the alert type, vibration and sound.
class AlertTiles extends ConsumerWidget {
  const new({
    required this.delivery,
    required this.vibration,
    required this.soundId,
    required this.onDelivery,
    required this.onVibration,
    required this.onSound,
    this.hasAdhan = false,
    super.key,
  });

  final ReminderDelivery delivery;
  final ReminderVibration vibration;
  final String soundId;
  final bool hasAdhan;
  final ValueChanged<ReminderDelivery> onDelivery;
  final ValueChanged<ReminderVibration> onVibration;
  final ValueChanged<String> onSound;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final device = ref.watch(servicesProvider).device;
    // On iPhone the system alone decides about vibration.
    final canChoose =
        device.isAndroid && (ref.watch(canVibrateProvider).value ?? true);
    // The switch for every reminder leaves no sound to choose here.
    final overruled =
        canChoose &&
        delivery != ReminderDelivery.silent &&
        ref.watch(settingsProvider.select((s) => s.notifications.vibrateOnly));
    final onlyVibrates = overruled || delivery == ReminderDelivery.vibrate;
    final custom = ref.watch(settingsProvider.select((s) => s.customSounds));
    // The app has no recording of the adhan. Whoever chose it before this was
    // asked for keeps it.
    final offersAdhan =
        hasAdhan && (custom.isNotEmpty || delivery == ReminderDelivery.adhan);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (overruled)
          SettingRow(
            label: l10n.delivery,
            value: l10n.deliveryVibrate,
            onTap: null,
          )
        else
          ChoiceTile<ReminderDelivery>(
            label: l10n.delivery,
            hint: switch (delivery) {
              ReminderDelivery.silent => l10n.silentHint,
              ReminderDelivery.vibrate => null,
              ReminderDelivery.standard => [
                l10n.soundHint,
                if (hasAdhan && !offersAdhan) l10n.addAdhanHint,
              ].join(' '),
              ReminderDelivery.adhan => l10n.adhanHint,
            },
            note:
                delivery == ReminderDelivery.adhan &&
                    !custom.containsKey(soundId)
                ? l10n.adhanPlaceholderHint
                : null,
            value: delivery,
            options: {
              ReminderDelivery.silent: l10n.deliverySilent,
              if (canChoose || onlyVibrates)
                ReminderDelivery.vibrate: l10n.deliveryVibrate,
              ReminderDelivery.standard: l10n.deliveryStandard,
              if (offersAdhan) ReminderDelivery.adhan: l10n.deliveryAdhan,
            },
            onChanged: onDelivery,
          ),
        if (canChoose && delivery != ReminderDelivery.silent) ...[
          const Divider(height: 1),
          ChoiceTile<ReminderVibration>(
            label: l10n.vibration,
            value: onlyVibrates ? vibration.orNormal : vibration,
            options: {
              if (!onlyVibrates) ReminderVibration.off: l10n.off,
              ReminderVibration.brief: l10n.vibrationBrief,
              ReminderVibration.normal: l10n.vibrationNormal,
              ReminderVibration.long: l10n.vibrationLong,
              ReminderVibration.pulsing: l10n.vibrationPulsing,
            },
            onChanged: (v) {
              onVibration(v);
              // Lets the user feel the choice.
              unawaited(device.previewVibration(v));
            },
          ),
        ],
        if (!overruled &&
            (delivery == ReminderDelivery.standard ||
                delivery == ReminderDelivery.adhan)) ...[
          const Divider(height: 1),
          SoundTile(soundId: soundId, onChanged: onSound),
        ],
      ],
    );
  }
}
