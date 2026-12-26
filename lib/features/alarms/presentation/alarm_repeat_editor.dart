import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/alarms/presentation/alarm_repeat_days.dart';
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
      .ramadan => YearlyRepeat(_ramadanMonth, wholeMonth, isHijri: true),
      .monthly => MonthlyRepeat({today.day}, isHijri: false),
      .yearly => yearlyFrom(ref, isHijri: true),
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
    final WeeklyRepeat weekly => WeeklyDays(
      alarm: widget.alarm,
      repeat: weekly,
      today: today,
      onRepeat: _set,
      onChanged: widget.onChanged,
    ),
    final IntervalRepeat interval => IntervalDays(
      repeat: interval,
      today: today,
      onChanged: _set,
    ),
    final MonthlyRepeat monthly => MonthlyDays(
      repeat: monthly,
      onChanged: _set,
    ),
    final YearlyRepeat yearly => YearlyDays(
      repeat: yearly,
      isRamadan: _kind == .ramadan,
      onChanged: _set,
    ),
    final DatesRepeat dates => ChosenDates(
      repeat: dates,
      today: today,
      onChanged: _set,
    ),
  };
}
