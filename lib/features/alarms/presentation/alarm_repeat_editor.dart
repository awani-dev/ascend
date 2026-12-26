import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/alarms/presentation/choice_grid.dart';
import 'package:ascend/features/settings/presentation/setting_tiles.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _RepeatKind {
  everyDay,
  weekly,
  once,
  ramadan,
  monthly,
  yearly,
  interval,
  dates;

  /// The kind that shows [alarm] with the fewest choices.
  factory of(Alarm alarm) => switch (alarm.repeat) {
    WeeklyRepeat(:final weekdays, every: 1)
        when weekdays.length == 7 && alarm.dayTimes.isEmpty =>
      everyDay,
    WeeklyRepeat() => weekly,
    OnceRepeat() => once,
    YearlyRepeat(month: _ramadanMonth, isHijri: true) => ramadan,
    MonthlyRepeat() => monthly,
    YearlyRepeat() => yearly,
    IntervalRepeat() => interval,
    DatesRepeat() => dates,
  };

  /// The others wait behind "More".
  bool get isCommon => index <= ramadan.index;
}

const _ramadanMonth = 9;

/// The days on which the alarm rings.
class AlarmRepeatEditor extends ConsumerStatefulWidget {
  const new({required this.alarm, required this.onChanged, super.key});

  final Alarm alarm;
  final ValueChanged<Alarm> onChanged;

  @override
  ConsumerState<AlarmRepeatEditor> createState() => _AlarmRepeatEditorState();
}

class _AlarmRepeatEditorState extends ConsumerState<AlarmRepeatEditor> {
  // Kept, so that choosing all seven days, or Ramadan from the months, does
  // not change the page under the finger.
  late _RepeatKind _kind = .of(widget.alarm);
  late bool _showsAll = !_kind.isCommon;

  void _set(AlarmRepeat repeat) {
    // Only chosen weekdays can have a time of their own.
    final days = repeat is WeeklyRepeat && _kind == .weekly
        ? repeat.weekdays
        : const <int>{};
    widget.onChanged(
      widget.alarm.copyWith(
        repeat: repeat,
        dayTimes: {
          for (final e in widget.alarm.dayTimes.entries)
            if (days.contains(e.key)) e.key: e.value,
        },
      ),
    );
  }

  void _choose(_RepeatKind kind) {
    if (_kind == kind) return;
    setState(() => _kind = kind);
    final today = ref.read(todayProvider);
    _set(switch (kind) {
      .everyDay => const WeeklyRepeat(WeeklyRepeat.allDays),
      .weekly => WeeklyRepeat({today.weekday}),
      .once => const OnceRepeat(),
      .ramadan => YearlyRepeat(_ramadanMonth, _wholeMonth, isHijri: true),
      .monthly => MonthlyRepeat({today.day}, isHijri: false),
      .yearly => _yearlyFrom(ref, isHijri: true),
      .interval => IntervalRepeat(2, today),
      .dates => DatesRepeat({today.addDays(1)}),
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final today = ref.watch(todayProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EaseSize(
          alignment: AlignmentDirectional.topStart,
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final kind in _RepeatKind.values)
                if (_showsAll || kind.isCommon)
                  ChoiceChip(
                    label: Text(switch (kind) {
                      .everyDay => l10n.everyDay,
                      .weekly => l10n.repeatWeekly,
                      .once => l10n.once,
                      .ramadan => format.hijriMonth(_ramadanMonth),
                      .monthly => l10n.repeatMonthly,
                      .yearly => l10n.repeatYearly,
                      .interval => l10n.repeatInterval,
                      .dates => l10n.repeatDates,
                    }),
                    selected: _kind == kind,
                    onSelected: (_) => _choose(kind),
                  ),
              if (!_showsAll)
                ActionChip(
                  avatar: const Icon(Icons.expand_more_outlined),
                  label: Text(l10n.more),
                  onPressed: () => setState(() => _showsAll = true),
                ),
            ],
          ),
        ),
        FadeSwitcher(
          alignment: Alignment.topCenter,
          child: SizedBox(
            key: ValueKey(_kind),
            width: double.infinity,
            child: _kind == .everyDay
                ? null
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _details(today),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _details(CivilDate today) => switch (widget.alarm.repeat) {
    OnceRepeat() => HintText(context.l10n.ringsOnce),
    final WeeklyRepeat weekly => _Weekly(
      alarm: widget.alarm,
      repeat: weekly,
      today: today,
      onRepeat: _set,
      onChanged: widget.onChanged,
    ),
    final IntervalRepeat interval => _Interval(
      repeat: interval,
      today: today,
      onChanged: _set,
    ),
    final MonthlyRepeat monthly => _Monthly(repeat: monthly, onChanged: _set),
    final YearlyRepeat yearly => _Yearly(
      repeat: yearly,
      isRamadan: _kind == .ramadan,
      onChanged: _set,
    ),
    final DatesRepeat dates => _Dates(
      repeat: dates,
      today: today,
      onChanged: _set,
    ),
  };
}

Set<int> _toggled(Set<int> days, int day) =>
    days.contains(day) ? days.difference({day}) : {...days, day};

class _Weekly extends ConsumerWidget {
  const new({
    required this.alarm,
    required this.repeat,
    required this.today,
    required this.onRepeat,
    required this.onChanged,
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
    final first = format.display.firstWeekday;
    final ordered = [for (var i = 0; i < 7; i++) (first - 1 + i) % 7 + 1];
    final chosen = ordered.where(repeat.weekdays.contains).toList();
    final isLarge = MediaQuery.textScalerOf(context).scale(1) > 1.3;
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
YearlyRepeat _yearlyFrom(WidgetRef ref, {required bool isHijri}) {
  final today = ref.read(todayProvider);
  final hijri = isHijri ? ref.read(hijriOfDayProvider(today)) : null;
  return hijri == null
      ? YearlyRepeat(today.month, {today.day}, isHijri: false)
      : YearlyRepeat(hijri.month, {hijri.day}, isHijri: true);
}

/// 30 days, one more than some of the months have.
final Set<int> _wholeMonth = {for (var day = 1; day <= 30; day++) day};

class _Yearly extends ConsumerWidget {
  const new({
    required this.repeat,
    required this.isRamadan,
    required this.onChanged,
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
        ],
        _MonthDays(
          key: ValueKey(isHijri),
          days: days,
          length: length,
          ranges: {
            if (isHijri) ...{
              l10n.wholeMonth: _wholeMonth,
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

const _oddDays = {21, 23, 25, 27, 29};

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
