import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/settings/presentation/setting_widgets.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// What the alarm is measured from, and by how much.
class AlarmTimeEditor extends ConsumerWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final PrayerAlarm alarm;
  final ValueChanged<PrayerAlarm> onChanged;

  void _setAnchor(AlarmAnchor anchor) {
    // Times per day are minutes from the anchor, or times on the clock. One
    // kind means nothing as the other.
    final sameKind = (anchor is ClockAnchor) == (alarm.anchor is ClockAnchor);
    onChanged(
      alarm.copyWith(anchor: anchor, dayTimes: sameKind ? null : const {}),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final anchor = alarm.anchor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.anchor, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            ChoiceChip(
              avatar: const Icon(Icons.schedule_outlined),
              showCheckmark: false,
              label: Text(l10n.clockTime),
              selected: anchor is ClockAnchor,
              onSelected: (_) {
                if (anchor is! ClockAnchor) {
                  _setAnchor(const ClockAnchor(MinuteOfDay(6 * 60)));
                }
              },
            ),
            for (final option in AlarmAnchor.all)
              ChoiceChip(
                label: Text(format.anchor(option)),
                selected: anchor == option,
                onSelected: (_) => _setAnchor(option),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (anchor is ClockAnchor)
          TimeTile(
            label: l10n.ringAt,
            value: anchor.minute,
            onChanged: (minute) => _setAnchor(ClockAnchor(minute)),
          )
        else ...[
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<AlarmDirection>(
              segments: [
                ButtonSegment(
                  value: AlarmDirection.before,
                  label: Text(l10n.before),
                ),
                ButtonSegment(
                  value: AlarmDirection.after,
                  label: Text(l10n.after),
                ),
              ],
              selected: {alarm.direction},
              onSelectionChanged: (value) =>
                  onChanged(alarm.copyWith(direction: value.single)),
            ),
          ),
          StepperTile(
            label: l10n.offset,
            value: alarm.offset.value,
            text: format.minutes(alarm.offset.value),
            max: PrayerAlarm.maxOffset,
            step: 5,
            onChanged: (value) =>
                onChanged(alarm.copyWith(offset: Minutes(value))),
          ),
        ],
      ],
    );
  }
}

enum _Kind { once, weekly, interval, monthly, yearly, dates }

/// The days on which the alarm rings.
class AlarmRepeatEditor extends ConsumerWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final PrayerAlarm alarm;
  final ValueChanged<PrayerAlarm> onChanged;

  void _set(AlarmRepeat repeat) {
    // Only chosen weekdays can have a time of their own.
    final days = repeat is WeeklyRepeat ? repeat.weekdays : const <int>{};
    onChanged(
      alarm.copyWith(
        repeat: repeat,
        dayTimes: {
          for (final e in alarm.dayTimes.entries)
            if (days.contains(e.key)) e.key: e.value,
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final repeat = alarm.repeat;
    final kind = switch (repeat) {
      OnceRepeat() => _Kind.once,
      WeeklyRepeat() => _Kind.weekly,
      IntervalRepeat() => _Kind.interval,
      MonthlyRepeat() => _Kind.monthly,
      YearlyRepeat() => _Kind.yearly,
      DatesRepeat() => _Kind.dates,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.repeat, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final (option, label) in [
              (_Kind.once, l10n.once),
              (_Kind.weekly, l10n.repeatWeekly),
              (_Kind.interval, l10n.repeatInterval),
              (_Kind.monthly, l10n.repeatMonthly),
              (_Kind.yearly, l10n.repeatYearly),
              (_Kind.dates, l10n.repeatDates),
            ])
              ChoiceChip(
                label: Text(label),
                selected: kind == option,
                onSelected: (_) {
                  if (kind == option) return;
                  _set(switch (option) {
                    _Kind.once => const OnceRepeat(),
                    _Kind.weekly => const WeeklyRepeat(WeeklyRepeat.allDays),
                    _Kind.interval => IntervalRepeat(2, today),
                    _Kind.monthly => MonthlyRepeat({today.day}, isHijri: false),
                    _Kind.yearly => _yearlyFrom(ref, isHijri: true),
                    _Kind.dates => DatesRepeat({today.addDays(1)}),
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        FadeSwitcher(
          child: SizedBox(
            key: ValueKey(kind),
            width: double.infinity,
            child: switch (repeat) {
              OnceRepeat() => Text(l10n.ringsOnce),
              final WeeklyRepeat weekly => _Weekly(
                alarm: alarm,
                repeat: weekly,
                today: today,
                onRepeat: _set,
                onChanged: onChanged,
              ),
              final IntervalRepeat interval => _Interval(
                repeat: interval,
                today: today,
                onChanged: _set,
              ),
              final MonthlyRepeat monthly => _Monthly(
                repeat: monthly,
                onChanged: _set,
              ),
              final YearlyRepeat yearly => _Yearly(
                repeat: yearly,
                onChanged: _set,
              ),
              final DatesRepeat dates => _Dates(
                repeat: dates,
                today: today,
                onChanged: _set,
              ),
            },
          ),
        ),
      ],
    );
  }
}

class _Weekly extends ConsumerWidget {
  const new({
    required this.alarm,
    required this.repeat,
    required this.today,
    required this.onRepeat,
    required this.onChanged,
  });

  final PrayerAlarm alarm;
  final WeeklyRepeat repeat;
  final CivilDate today;
  final ValueChanged<AlarmRepeat> onRepeat;
  final ValueChanged<PrayerAlarm> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final first = format.display.firstWeekday;
    final ordered = [for (var i = 0; i < 7; i++) (first - 1 + i) % 7 + 1];
    final chosen = ordered.where(repeat.weekdays.contains).toList();
    void setDayTime(int day, int time) =>
        onChanged(alarm.copyWith(dayTimes: {...alarm.dayTimes, day: time}));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final day in ordered)
              FilterChip(
                label: Text(format.weekdayShort(day)),
                showCheckmark: false,
                selected: repeat.weekdays.contains(day),
                onSelected: (on) => onRepeat(
                  WeeklyRepeat(
                    on
                        ? {...repeat.weekdays, day}
                        : repeat.weekdays.difference({day}),
                    every: repeat.every,
                    start: repeat.start,
                  ),
                ),
              ),
          ],
        ),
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
                min: -PrayerAlarm.maxOffset,
                max: PrayerAlarm.maxOffset,
                step: 5,
                onChanged: (time) => setDayTime(day, time),
              ),
      ],
    );
  }
}

class _Interval extends ConsumerWidget {
  const new({
    required this.repeat,
    required this.today,
    required this.onChanged,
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

class _Monthly extends ConsumerWidget {
  const new({required this.repeat, required this.onChanged});

  final MonthlyRepeat repeat;
  final ValueChanged<AlarmRepeat> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Hijri months have at most 30 days.
    final length = repeat.isHijri ? 30 : 31;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingSwitch(
          title: l10n.hijriMonths,
          value: repeat.isHijri,
          onChanged: (on) => onChanged(
            MonthlyRepeat(
              on ? repeat.days.difference({31}) : repeat.days,
              isHijri: on,
            ),
          ),
        ),
        const SizedBox(height: 4),
        _DayChips(
          days: repeat.days,
          length: length,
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
YearlyRepeat _yearlyFrom(WidgetRef ref, {required bool isHijri}) {
  final today = ref.read(todayProvider);
  final hijri = isHijri ? ref.read(hijriOfDayProvider(today)) : null;
  return hijri == null
      ? YearlyRepeat(today.month, {today.day}, isHijri: false)
      : YearlyRepeat(hijri.month, {hijri.day}, isHijri: true);
}

class _Yearly extends ConsumerWidget {
  const new({required this.repeat, required this.onChanged});

  final YearlyRepeat repeat;
  final ValueChanged<AlarmRepeat> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final YearlyRepeat(:month, :days, :isHijri) = repeat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingSwitch(
          title: l10n.hijriMonths,
          value: isHijri,
          // The same numbers would be another day, so it begins anew.
          onChanged: (on) => onChanged(_yearlyFrom(ref, isHijri: on)),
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
        _DayChips(
          days: days,
          length: YearlyRepeat.longest(month, isHijri: isHijri),
          onChanged: (days) =>
              onChanged(YearlyRepeat(month, days, isHijri: isHijri)),
        ),
        if (repeat.canSkip) ...[
          const SizedBox(height: 8),
          Text(l10n.yearDayHint),
        ],
      ],
    );
  }
}

/// The days of a month, any number of which can be chosen.
class _DayChips extends ConsumerWidget {
  const new({
    required this.days,
    required this.length,
    required this.onChanged,
  });

  final Set<int> days;
  final int length;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (var day = 1; day <= length; day++)
          FilterChip(
            label: Text(format.digits(day)),
            showCheckmark: false,
            selected: days.contains(day),
            onSelected: (on) =>
                onChanged(on ? {...days, day} : days.difference({day})),
          ),
      ],
    );
  }
}

class _Dates extends ConsumerWidget {
  const new({
    required this.repeat,
    required this.today,
    required this.onChanged,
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
