import 'package:ascend/core/controls/choice_grid.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/alarms/presentation/alarm_month_days.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Weekdays, each with a time of its own if wanted, and every how many weeks.
class WeeklyDays extends ConsumerWidget {
  const new({
    required this.alarm,
    required this.repeat,
    required this.today,
    required this.onRepeat,
    required this.onChanged,
    super.key,
  });

  final Alarm alarm;
  final WeeklyRepeat repeat;
  final CivilDate today;
  final ValueChanged<AlarmRepeat> onRepeat;
  final ValueChanged<Alarm> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final ordered = format.display.weekdays;
    final chosen = ordered.where(repeat.weekdays.contains).toList();
    final isLarge = context.hasLargeText;
    void setDayTime(int day, int time) =>
        onChanged(alarm.copyWith(dayTimes: {...alarm.dayTimes, day: time}));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ChoiceGrid(
          values: ordered,
          chosen: repeat.weekdays,
          label: isLarge ? format.weekdayNarrow : format.weekdayShort,
          name: format.weekdayLong,
          onTap: (day) => onRepeat(
            WeeklyRepeat(
              toggledDay(repeat.weekdays, day),
              every: repeat.every,
              start: repeat.start,
            ),
          ),
        ),
        const SizedBox(height: 4),
        StepperTile(
          label: l10n.howOften,
          value: repeat.every,
          text: format.digits(l10n.everyNWeeks(repeat.every)),
          min: 1,
          max: WeeklyRepeat.maxEvery,
          onChanged: (every) => onRepeat(
            WeeklyRepeat(
              repeat.weekdays,
              every: every,
              start: repeat.start ?? today,
            ),
          ),
        ),
        if (repeat.every > 1)
          _StartTile(
            value: repeat.start ?? today,
            today: today,
            onChanged: (start) => onRepeat(
              WeeklyRepeat(repeat.weekdays, every: repeat.every, start: start),
            ),
          ),
        if (chosen.isNotEmpty)
          SettingSwitch(
            title: l10n.differentTimes,
            value: alarm.dayTimes.isNotEmpty,
            onChanged: (on) => onChanged(
              alarm.copyWith(
                dayTimes: on
                    ? {for (final day in chosen) day: alarm.baseTime}
                    : const {},
              ),
            ),
          ),
        if (alarm.dayTimes.isNotEmpty)
          for (final day in chosen)
            if (alarm.anchor is ClockAnchor)
              TimeTile(
                label: format.weekdayLong(day),
                value: MinuteOfDay(alarm.timeOn(day)),
                onChanged: (minute) => setDayTime(day, minute.value),
              )
            else
              StepperTile(
                label: format.weekdayLong(day),
                value: alarm.timeOn(day),
                text: format.alarmRuleOn(alarm, day),
                min: -Alarm.maxOffset,
                max: Alarm.maxOffset,
                step: 5,
                onChanged: (time) => setDayTime(day, time),
              ),
      ],
    );
  }
}

/// Every so many days, from a first day on.
class IntervalDays extends ConsumerWidget {
  const new({
    required this.repeat,
    required this.today,
    required this.onChanged,
    super.key,
  });

  final IntervalRepeat repeat;
  final CivilDate today;
  final ValueChanged<AlarmRepeat> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    children: [
      StepperTile(
        label: context.l10n.howOften,
        value: repeat.every,
        text: ref
            .formatter(context)
            .digits(context.l10n.everyNDays(repeat.every)),
        min: 1,
        max: IntervalRepeat.maxEvery,
        onChanged: (every) => onChanged(IntervalRepeat(every, repeat.start)),
      ),
      _StartTile(
        value: repeat.start,
        today: today,
        onChanged: (start) => onChanged(IntervalRepeat(repeat.every, start)),
      ),
    ],
  );
}

/// Single dates, picked one by one.
class ChosenDates extends ConsumerWidget {
  const new({
    required this.repeat,
    required this.today,
    required this.onChanged,
    super.key,
  });

  final DatesRepeat repeat;
  final CivilDate today;
  final ValueChanged<AlarmRepeat> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final date in repeat.dates.toList()..sort())
          InputChip(
            label: Text(format.shortDate(date)),
            deleteButtonTooltipMessage: l10n.removeDate,
            onDeleted: () =>
                onChanged(DatesRepeat(repeat.dates.difference({date}))),
          ),
        ActionChip(
          avatar: const Icon(Icons.add_outlined),
          label: Text(l10n.addDate),
          onPressed: () async {
            final date = await _pickDate(
              context,
              initial: today.addDays(1),
              today: today,
            );
            if (date != null) onChanged(DatesRepeat({...repeat.dates, date}));
          },
        ),
      ],
    );
  }
}

class _StartTile extends ConsumerWidget {
  const new({
    required this.value,
    required this.today,
    required this.onChanged,
  });

  final CivilDate value;
  final CivilDate today;
  final ValueChanged<CivilDate> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(context.l10n.startingOn),
    subtitle: Text(ref.formatter(context).shortDate(value)),
    trailing: const Icon(Icons.edit_calendar_outlined),
    onTap: () async {
      final date = await _pickDate(context, initial: value, today: today);
      if (date != null) onChanged(date);
    },
  );
}

Future<CivilDate?> _pickDate(
  BuildContext context, {
  required CivilDate initial,
  required CivilDate today,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: initial.asLocalMidnight,
    // An alarm that is already running may have started in the past.
    firstDate: (initial.compareTo(today) < 0 ? initial : today).asLocalMidnight,
    // As far as the next ring is looked for.
    lastDate: today.addDays(365).asLocalMidnight,
  );
  return picked == null ? null : CivilDate.of(picked);
}
