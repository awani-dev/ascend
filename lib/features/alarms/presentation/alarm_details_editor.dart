import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/format.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/challenge_tile.dart';
import 'package:ascend/features/settings/presentation/sound_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The name and the sound of the alarm, and what few people change.
class AlarmDetailsEditor extends StatefulWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  @override
  State<AlarmDetailsEditor> createState() => _AlarmDetailsEditorState();
}

class _AlarmDetailsEditorState extends State<AlarmDetailsEditor> {
  late final _label = TextEditingController(text: widget.alarm.label);

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AlarmDetailsEditor(:alarm, :onChanged) = widget;
    return Column(
      children: [
        TextField(
          controller: _label,
          maxLength: 60,
          decoration: InputDecoration(
            labelText: l10n.label,
            helperText: l10n.labelHint,
            // The limit matters only close to it.
            counterText: alarm.label.length < 50 ? '' : null,
            helperMaxLines: 3,
          ),
          onChanged: (text) => onChanged(alarm.copyWith(label: text)),
        ),
        SoundTile(
          soundId: alarm.soundId,
          onChanged: (id) => onChanged(alarm.copyWith(soundId: id)),
        ),
        _More(alarm: alarm, onChanged: onChanged),
      ],
    );
  }
}

/// The choices that few people change, folded under what they are now.
class _More extends ConsumerWidget {
  const new({required this.alarm, required this.onChanged});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  /// What the folded choices are, so that nobody has to open them to see.
  String _summary(Formatter format) {
    final l10n = format.l10n;
    return [
      if (alarm.vibrate) l10n.vibrate,
      if (alarm.maxSnoozes == 0)
        l10n.noSnoozeHint
      else
        '${l10n.snooze}: ${format.minutes(alarm.snooze.value)}',
      if (alarm.challenge == .shake) l10n.challengeShake,
      if (alarm.challenge == .math) l10n.challengeMath,
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(l10n.more),
      subtitle: Text(_summary(format)),
      shape: const Border(),
      collapsedShape: const Border(),
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.vibrate),
          value: alarm.vibrate,
          onChanged: (value) => onChanged(alarm.copyWith(vibrate: value)),
        ),
        StepperTile(
          label: l10n.snoozeLength,
          value: alarm.snooze.value,
          text: format.minutes(alarm.snooze.value),
          min: 1,
          max: 60,
          onChanged: (value) =>
              onChanged(alarm.copyWith(snooze: Minutes(value))),
        ),
        if (ref.watch(servicesProvider).device.isAndroid)
          StepperTile(
            label: l10n.snoozeLimit,
            hint: alarm.maxSnoozes == 0
                ? l10n.noSnoozeHint
                : format.digits(l10n.snoozeLimitHint),
            value: alarm.maxSnoozes,
            text: format.digits(alarm.maxSnoozes),
            max: 20,
            onChanged: (value) => onChanged(alarm.copyWith(maxSnoozes: value)),
          )
        else
          // iOS does not count them.
          SettingSwitch(
            title: l10n.snooze,
            value: alarm.maxSnoozes > 0,
            onChanged: (on) => onChanged(
              alarm.copyWith(maxSnoozes: on ? Alarm.defaultSnoozes : 0),
            ),
          ),
        ChallengeTile(
          value: alarm.challenge,
          onChanged: (value) => onChanged(alarm.copyWith(challenge: value)),
        ),
      ],
    );
  }
}
