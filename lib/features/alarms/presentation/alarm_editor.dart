import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/alarm_deletion.dart';
import 'package:ascend/features/alarms/presentation/alarm_schedule_editor.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/alarms/presentation/rings_in.dart';
import 'package:ascend/features/settings/presentation/setting_widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showAlarmEditor(BuildContext context, PrayerAlarm alarm) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AlarmEditor(alarm),
    );

class _AlarmEditor extends ConsumerStatefulWidget {
  const new(this.initial);
  final PrayerAlarm initial;

  @override
  ConsumerState<_AlarmEditor> createState() => _AlarmEditorState();
}

class _AlarmEditorState extends ConsumerState<_AlarmEditor> {
  late PrayerAlarm _alarm = widget.initial;
  late final _label = TextEditingController(text: widget.initial.label);

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  void _set(PrayerAlarm alarm) => setState(() => _alarm = alarm);

  Future<void> _save() async {
    final controller = ref.read(alarmsProvider.notifier);
    final navigator = Navigator.of(context);
    final device = ref.read(servicesProvider).device;
    await controller.save(
      _alarm.copyWith(label: _label.text.trim(), enabled: true),
    );
    // Asked here, where the reason is obvious.
    await device.requestNotifications();
    await device.requestAlarms();
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final schedule = ref.watch(scheduleProvider);
    ref.watch(alarmTriggerProvider);
    final controller = ref.read(alarmsProvider.notifier);
    final next = controller.nextTrigger(_alarm);
    final waits = controller.waitsForFast(_alarm);
    // Without a place nothing can be calculated yet, but it can be saved.
    final neverRings = schedule != null && next == null && !waits;
    final isSaved =
        ref
            .watch(alarmsProvider)
            .value
            ?.any((alarm) => alarm.id == widget.initial.id) ??
        false;
    // The header is always in view, so very large text must leave it room.
    final isLarge = MediaQuery.textScalerOf(context).scale(10) > 14;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The ring time and Save stay in view while the options scroll.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.alarm_outlined,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              neverRings
                                  ? l10n.noUpcoming
                                  : waits
                                  ? l10n.waitsForFast
                                  : next == null || schedule == null
                                  ? l10n.noNextRing
                                  : l10n.nextRings(
                                      format.shortDate(schedule.dateAt(next)),
                                      format.time(next, schedule.place.zoneId),
                                    ),
                              key: const ValueKey('alarm-preview'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (next != null && !isLarge)
                            RingsIn(
                              next,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (next != null && isLarge) ...[
                    RingsIn(next, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 16),
                  ],
                  AlarmTimeEditor(alarm: _alarm, onChanged: _set),
                  const SizedBox(height: 16),
                  AlarmRepeatEditor(alarm: _alarm, onChanged: _set),
                  const SizedBox(height: 16),
                  AlarmOccasionEditor(alarm: _alarm, onChanged: _set),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _label,
                    maxLength: 60,
                    decoration: InputDecoration(labelText: l10n.label),
                  ),
                  SoundTile(
                    soundId: _alarm.soundId,
                    onChanged: (id) => _set(_alarm.copyWith(soundId: id)),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.vibrate),
                    value: _alarm.vibrate,
                    onChanged: (value) => _set(_alarm.copyWith(vibrate: value)),
                  ),
                  StepperTile(
                    label: l10n.snoozeLength,
                    value: _alarm.snooze.value,
                    text: format.minutes(_alarm.snooze.value),
                    min: 1,
                    max: 60,
                    onChanged: (value) =>
                        _set(_alarm.copyWith(snooze: Minutes(value))),
                  ),
                  StepperTile(
                    label: l10n.snoozeLimit,
                    value: _alarm.maxSnoozes,
                    text: format.digits(_alarm.maxSnoozes),
                    max: 20,
                    onChanged: (value) =>
                        _set(_alarm.copyWith(maxSnoozes: value)),
                  ),
                  ChoiceTile<DismissChallenge>(
                    label: l10n.challenge,
                    value: _alarm.challenge,
                    options: {
                      DismissChallenge.none: l10n.challengeNone,
                      DismissChallenge.shake: l10n.challengeShake,
                      DismissChallenge.math: l10n.challengeMath,
                    },
                    onChanged: (value) =>
                        _set(_alarm.copyWith(challenge: value)),
                  ),
                  if (_alarm.challenge != DismissChallenge.none &&
                      !ref.watch(servicesProvider).device.isAndroid)
                    Text(l10n.challengeAndroidOnly),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                if (isSaved) ...[
                  IconButton.outlined(
                    tooltip: l10n.deleteAlarm,
                    onPressed: () {
                      deleteAlarm(
                        context,
                        ref.read(alarmsProvider.notifier),
                        widget.initial,
                      );
                      Navigator.of(context).pop();
                    },
                    icon: const Icon(Icons.delete_outlined),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: neverRings ? null : () => unawaited(_save()),
                    child: Text(l10n.save),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
