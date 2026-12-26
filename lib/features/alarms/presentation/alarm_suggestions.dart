import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';

/// Ready-made alarms for someone who has none, made from a new [draft].
List<Alarm> alarmSuggestions(Alarm draft) => [
  fajrSuggestion(draft),
  draft.copyWith(
    anchor: const LastThirdAnchor(),
    offset: const Minutes(0),
    repeat: _daily,
  ),
  draft.copyWith(
    anchor: const PrayerAnchor(Prayer.dhuhr),
    offset: const Minutes(60),
    repeat: const WeeklyRepeat({DateTime.friday}),
  ),
  draft.copyWith(
    anchor: const LastThirdAnchor(),
    offset: const Minutes(0),
    repeat: const YearlyRepeat(9, YearlyRepeat.lastTenDays, isHijri: true),
  ),
];

/// The first of them, which the setup offers too.
Alarm fajrSuggestion(Alarm draft) => draft.copyWith(
  anchor: const PrayerAnchor(Prayer.fajr),
  offset: const Minutes(30),
  repeat: _daily,
);

const _daily = WeeklyRepeat(WeeklyRepeat.allDays);
