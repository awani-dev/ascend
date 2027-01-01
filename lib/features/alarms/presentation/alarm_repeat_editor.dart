import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/alarms/presentation/alarm_month_days.dart';
import 'package:ascend/features/alarms/presentation/alarm_repeat_days.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _RepeatKind {
  once,
  everyDay,
  weekly,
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

  bool get hasDetails => this != once && this != everyDay;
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
        SectionHeading(l10n.repeat),
        const SizedBox(height: 8),
        RadioGroup<_RepeatKind>(
          groupValue: _kind,
          onChanged: (kind) => _choose(kind ?? _kind),
          child: Column(
            children: [
              for (final kind in _RepeatKind.values) ...[
                RadioListTile<_RepeatKind>(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.trailing,
                  value: kind,
                  title: Text(switch (kind) {
                    .once => l10n.once,
                    .everyDay => l10n.everyDay,
                    .weekly => l10n.repeatWeekly,
                    .ramadan => format.hijriMonth(_ramadanMonth),
                    .monthly => l10n.repeatMonthly,
                    .yearly => l10n.repeatYearly,
                    .interval => l10n.repeatInterval,
                    .dates => l10n.repeatDates,
                  }),
                ),
                EaseSize(
                  alignment: Alignment.topCenter,
                  child: kind == _kind && kind.hasDetails
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _details(today),
                        )
                      : const SizedBox(width: double.infinity),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _details(CivilDate today) => switch (widget.alarm.repeat) {
    OnceRepeat() => const SizedBox.shrink(),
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
