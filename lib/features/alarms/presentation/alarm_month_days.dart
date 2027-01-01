import 'package:ascend/core/controls/choice_grid.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// [days] with [day] added, or taken out if it was in them.
Set<int> toggledDay(Set<int> days, int day) =>
    days.contains(day) ? days.difference({day}) : {...days, day};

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
                        widget.onChanged(toggledDay(widget.days, day)),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

const _oddDays = {21, 23, 25, 27, 29};
