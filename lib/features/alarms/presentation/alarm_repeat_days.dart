import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/alarms/presentation/choice_grid.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Set<int> _toggled(Set<int> days, int day) =>
    days.contains(day) ? days.difference({day}) : {...days, day};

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
              _toggled(repeat.weekdays, day),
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

/// Days of every month, Hijri or Gregorian.
class MonthlyDays extends ConsumerWidget {
  const new({required this.repeat, required this.onChanged, super.key});

  final MonthlyRepeat repeat;
  final ValueChanged<AlarmRepeat> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingSwitch(
          title: l10n.hijriMonths,
          subtitle: l10n.hijriMonthsHint,
          value: repeat.isHijri,
          onChanged: (on) => onChanged(
            MonthlyRepeat(
              on ? repeat.days.difference({31}) : repeat.days,
              isHijri: on,
            ),
          ),
        ),
        const SizedBox(height: 4),
        _MonthDays(
          // The calendars have their own.
          key: ValueKey(repeat.isHijri),
          days: repeat.days,
          // Hijri months have at most 30 days.
          length: repeat.isHijri ? 30 : 31,
          ranges: {
            if (repeat.isHijri) l10n.fastWhiteDays: const {13, 14, 15},
          },
          onChanged: (days) =>
              onChanged(MonthlyRepeat(days, isHijri: repeat.isHijri)),
        ),
        if (repeat.days.any((day) => day > 28)) ...[
          const SizedBox(height: 8),
          Text(l10n.monthDayHint),
        ],
      ],
    );
  }
}

/// Today, every year.
YearlyRepeat yearlyFrom(WidgetRef ref, {required bool isHijri}) {
  final today = ref.read(todayProvider);
  final hijri = isHijri ? ref.read(hijriOfDayProvider(today)) : null;
  return hijri == null
      ? YearlyRepeat(today.month, {today.day}, isHijri: false)
      : YearlyRepeat(hijri.month, {hijri.day}, isHijri: true);
}

/// 30 days, one more than some of the months have.
final Set<int> wholeMonth = {for (var day = 1; day <= 30; day++) day};

/// Days of one month, every year.
class YearlyDays extends ConsumerWidget {
  const new({
    required this.repeat,
    required this.isRamadan,
    required this.onChanged,
    super.key,
  });

  final YearlyRepeat repeat;

  /// Leaves out the choice of the month.
  final bool isRamadan;
  final ValueChanged<AlarmRepeat> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final YearlyRepeat(:month, :days, :isHijri) = repeat;
    final length = YearlyRepeat.longest(month, isHijri: isHijri);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isRamadan) ...[
          SettingSwitch(
            title: l10n.hijriMonths,
            subtitle: l10n.hijriMonthsHint,
            value: isHijri,
            // The same numbers would be another day, so it begins anew.
            onChanged: (on) => onChanged(yearlyFrom(ref, isHijri: on)),
          ),
          ChoiceTile<int>(
            label: l10n.month,
            value: month,
            options: {
              for (var m = 1; m <= 12; m++)
                m: isHijri ? format.hijriMonth(m) : format.monthName(m),
            },
            onChanged: (month) {
              final length = YearlyRepeat.longest(month, isHijri: isHijri);
              onChanged(
                YearlyRepeat(month, {
                  for (final day in days)
                    if (day <= length) day,
                }, isHijri: isHijri),
              );
            },
          ),
          const SizedBox(height: 4),
        ],
        _MonthDays(
          key: ValueKey(isHijri),
          days: days,
          length: length,
          ranges: {
            if (isHijri) ...{
              l10n.wholeMonth: wholeMonth,
              format.digits(l10n.firstTenDays): YearlyRepeat.firstTenDays,
              format.digits(l10n.lastTenDays): YearlyRepeat.lastTenDays,
            },
            // One of their nights is the Night of Decree (al-Bukhari 2017).
            if (isRamadan) format.dayNumbers(_oddDays): _oddDays,
          },
          onChanged: (days) =>
              onChanged(YearlyRepeat(month, days, isHijri: isHijri)),
        ),
        // Who chose the days before it as well expects no more of the end.
        if (repeat.canSkip && !days.contains(length - 1)) ...[
          const SizedBox(height: 8),
          Text(l10n.yearDayHint),
        ],
      ],
    );
  }
}

/// The days of a month: a few [ranges] by name, or any of them.
class _MonthDays extends ConsumerStatefulWidget {
  const new({
    required this.days,
    required this.length,
    required this.ranges,
    required this.onChanged,
    super.key,
  });

  final Set<int> days;
  final int length;
  final Map<String, Set<int>> ranges;
  final ValueChanged<Set<int>> onChanged;

  @override
  ConsumerState<_MonthDays> createState() => _MonthDaysState();
}

class _MonthDaysState extends ConsumerState<_MonthDays> {
  late bool _isOwn = !widget.ranges.values.any(_isChosen);

  bool _isChosen(Set<int> range) => setEquals(range, widget.days);

  @override
  Widget build(BuildContext context) {
    final format = ref.formatter(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.ranges.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final MapEntry(key: name, value: range)
                  in widget.ranges.entries)
                ChoiceChip(
                  label: Text(name),
                  selected: !_isOwn && _isChosen(range),
                  onSelected: (_) {
                    setState(() => _isOwn = false);
                    widget.onChanged(range);
                  },
                ),
              ChoiceChip(
                label: Text(context.l10n.chooseDays),
                selected: _isOwn,
                onSelected: (_) => setState(() => _isOwn = true),
              ),
            ],
          ),
        EaseSize(
          alignment: Alignment.topCenter,
          child: _isOwn
              ? Padding(
                  padding: EdgeInsets.only(top: widget.ranges.isEmpty ? 0 : 8),
                  child: ChoiceGrid(
                    values: [
                      for (var day = 1; day <= widget.length; day++) day,
                    ],
                    chosen: widget.days,
                    label: format.digits,
                    onTap: (day) =>
                        widget.onChanged(_toggled(widget.days, day)),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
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

const _oddDays = {21, 23, 25, 27, 29};

Future<CivilDate?> _pickDate(
  BuildContext context, {
  required CivilDate initial,
  required CivilDate today,
}) async {
  DateTime local(CivilDate date) => DateTime(date.year, date.month, date.day);
  final picked = await showDatePicker(
    context: context,
    initialDate: local(initial),
    // An alarm that is already running may have started in the past.
    firstDate: local(initial.compareTo(today) < 0 ? initial : today),
    // As far as the next ring is looked for.
    lastDate: local(today.addDays(365)),
  );
  return picked == null
      ? null
      : CivilDate(picked.year, picked.month, picked.day);
}
