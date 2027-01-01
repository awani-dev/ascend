import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Map<DismissChallenge, String> challengeNames(AppLocalizations l10n) => {
  DismissChallenge.none: l10n.challengeNone,
  DismissChallenge.shake: l10n.challengeShake,
  DismissChallenge.math: l10n.challengeMath,
};

/// Null where there is nothing to explain.
String? challengeHint(
  AppLocalizations l10n,
  DismissChallenge value, {
  required bool isAndroid,
}) => value == DismissChallenge.none
    ? null
    : isAndroid
    ? l10n.challengeHint
    : l10n.challengeAndroidOnly;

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
      note: challengeHint(
        l10n,
        value,
        isAndroid: ref.watch(servicesProvider).device.isAndroid,
      ),
      value: value,
      options: challengeNames(l10n),
      onChanged: onChanged,
    );
  }
}
