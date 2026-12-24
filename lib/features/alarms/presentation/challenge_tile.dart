import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What it takes to stop a ringing alarm.
class ChallengeTile extends ConsumerWidget {
  const new({required this.value, required this.onChanged, super.key});

  final DismissChallenge value;
  final ValueChanged<DismissChallenge> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ChoiceTile<DismissChallenge>(
      label: l10n.challenge,
      hint: value == DismissChallenge.none
          ? null
          : ref.watch(servicesProvider).device.isAndroid
          ? l10n.challengeHint
          : l10n.challengeAndroidOnly,
      value: value,
      options: {
        DismissChallenge.none: l10n.challengeNone,
        DismissChallenge.shake: l10n.challengeShake,
        DismissChallenge.math: l10n.challengeMath,
      },
      onChanged: onChanged,
    );
  }
}
