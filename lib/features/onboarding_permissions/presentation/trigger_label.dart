import 'package:ascend/core/format.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/platform/device_platform.dart';

/// What a scheduled item is for, in words.
///
/// Reminder ids are made by `ReminderPlanner`: `day|prayer|b15`,
/// `day|duha|at`, `day|athkar|morning` or `day|fasting|iftar15`.
/// Alarm ids start with the id of their alarm.
String triggerLabel(
  PendingTrigger trigger,
  Formatter format,
  List<Alarm> alarms,
) {
  final l10n = format.l10n;
  if (trigger.kind == PendingKind.refresh) return l10n.countdownMoves;
  if (trigger.kind == PendingKind.silence) {
    return trigger.id.startsWith('on-') ? l10n.dndTurnsOn : l10n.dndTurnsOff;
  }
  final parts = trigger.id.split('|');
  if (trigger.kind != PendingKind.reminder) {
    if (parts.first == AlarmId.test.value) return l10n.testAlarm;
    final alarm = alarms.where((a) => a.id.value == parts.first).firstOrNull;
    if (alarm == null) return l10n.navAlarms;
    return alarm.label.isEmpty ? format.alarmRule(alarm) : alarm.label;
  }
  if (parts case [_, 'athkar', final period]) {
    return period == AthkarPeriod.morning.name
        ? l10n.morningAthkar
        : l10n.eveningAthkar;
  }
  if (parts case [_, 'fasting', final key]) {
    final name = key.startsWith('suhoor') ? l10n.suhoor : l10n.iftar;
    final offset = int.tryParse(key.replaceAll(RegExp('[a-z]'), ''));
    if (offset == null) return name;
    return l10n.beforeTime(
      format.minutes(offset),
      key.startsWith('suhoor') ? format.prayer(Prayer.fajr) : name,
    );
  }
  if (parts case [final day, final name, final key] when key.isNotEmpty) {
    final prayer = Prayer.values.asNameMap()[name];
    final extra = ExtraTime.values.asNameMap()[name];
    final label = prayer != null
        ? format.prayer(prayer, weekday: CivilDate.parse(day).weekday)
        : extra != null
        ? format.extra(extra)
        : null;
    if (label != null) {
      return switch ((key[0], int.tryParse(key.substring(1)))) {
        ('b', final m?) => l10n.beforeTime(format.minutes(m), label),
        ('a', final m?) => l10n.afterTime(format.minutes(m), label),
        _ => label,
      };
    }
  }
  return l10n.channelReminders;
}
