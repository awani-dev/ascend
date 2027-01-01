import 'dart:async';

import 'package:ascend/core/controls/setting_row.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/row_group.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/alarm_repeat_editor.dart';
import 'package:ascend/features/alarms/presentation/challenge_tile.dart';
import 'package:ascend/features/alarms/presentation/snooze_editor.dart';
import 'package:ascend/features/settings/presentation/sound_tile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef _Part = Widget Function(Alarm alarm, ValueChanged<Alarm> onChanged);

/// Opens one part of [alarm]. What is changed there counts at once.
void _open(
  BuildContext context,
  Alarm alarm,
  ValueChanged<Alarm> onChanged,
  _Part part, {
  bool hasTextField = false,
}) {
  var draft = alarm;
  unawaited(
    showSheet<void>(
      context,
      (_) => StatefulBuilder(
        builder: (_, setState) => PartSheet(
          hasTextField: hasTextField,
          child: part(draft, (value) {
            setState(() => draft = value);
            onChanged(value);
          }),
        ),
      ),
    ),
  );
}

/// The days on which the alarm rings, in one row.
class AlarmRepeatRow extends ConsumerWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingRow(
    label: context.l10n.repeat,
    value: ref.formatter(context).repeat(alarm.repeat),
    onTap: () => _open(
      context,
      alarm,
      onChanged,
      (alarm, onChanged) =>
          AlarmRepeatEditor(alarm: alarm, onChanged: onChanged),
    ),
  );
}

/// The sound and the name of the alarm, and what stops it. Each row says what
/// it is set to.
class AlarmDetailsEditor extends ConsumerWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final isAndroid = ref.watch(servicesProvider).device.isAndroid;
    return RowGroup(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.lg,
        vertical: Space.xs,
      ),
      children: [
        SoundTile(
          soundId: alarm.soundId,
          onChanged: (id) => onChanged(alarm.copyWith(soundId: id)),
        ),
        SettingRow(
          label: l10n.label,
          value: alarm.label.trim(),
          onTap: () => _open(
            context,
            alarm,
            onChanged,
            (alarm, onChanged) => _NameField(
              name: alarm.label,
              onChanged: (name) => onChanged(alarm.copyWith(label: name)),
            ),
            hasTextField: true,
          ),
        ),
        SettingRow(
          label: l10n.snooze,
          value: alarm.maxSnoozes == 0
              ? l10n.off
              : [
                  format.minutes(alarm.snooze.value),
                  // iOS does not count them.
                  if (isAndroid) format.digits('${alarm.maxSnoozes}×'),
                ].join(format.listSeparator),
          onTap: () => _open(
            context,
            alarm,
            onChanged,
            (alarm, onChanged) =>
                SnoozeEditor(alarm: alarm, onChanged: onChanged),
          ),
        ),
        SettingSwitch(
          title: l10n.vibrate,
          value: alarm.vibrate,
          onChanged: (on) => onChanged(alarm.copyWith(vibrate: on)),
        ),
        SettingRow(
          label: l10n.challenge,
          value: challengeNames(l10n)[alarm.challenge]!,
          hint: challengeHint(l10n, alarm.challenge, isAndroid: isAndroid),
          onTap: () async {
            final picked = await showChoices(
              context,
              title: l10n.challenge,
              value: alarm.challenge,
              options: challengeNames(l10n),
            );
            if (picked != null) onChanged(alarm.copyWith(challenge: picked));
          },
        ),
      ],
    );
  }
}

class _NameField extends StatefulWidget {
  const new({required this.name, required this.onChanged});

  final String name;
  final ValueChanged<String> onChanged;

  @override
  State<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends State<_NameField> {
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _name,
    autofocus: true,
    maxLength: 60,
    textInputAction: TextInputAction.done,
    decoration: InputDecoration(
      labelText: context.l10n.label,
      helperText: context.l10n.labelHint,
      // The limit matters only close to it.
      counterText: widget.name.length < 50 ? '' : null,
      helperMaxLines: 3,
    ),
    onChanged: widget.onChanged,
    onSubmitted: (_) => Navigator.of(context).pop(),
  );
}
