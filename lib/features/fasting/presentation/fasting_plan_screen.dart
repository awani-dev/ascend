import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_line.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/hijri/presentation/month_grid.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the plan and names its next day.
class FastingPlanTile extends ConsumerWidget {
  const new({this.padding, super.key});

  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    contentPadding: padding,
    leading: const Icon(Icons.event_repeat_outlined),
    title: Text(context.l10n.fastingDays),
    subtitle: const _NextFast(),
    trailing: const Icon(Icons.chevron_right_outlined),
    onTap: () => unawaited(context.push('/fasting')),
  );
}

class _NextFast extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(nextFastProvider);
    return Text(
      next == null
          ? context.l10n.fastNone
          : context.l10n.fastNext(ref.formatter(context).shortDate(next)),
    );
  }
}

/// Where a fast is narrated: the book and the number, in Arabic or English
/// like every other source in the app.
typedef _Source = ({String ar, String en});

const _Source _mondayThursday = (
  ar: 'الترمذي، برقم 745',
  en: 'Jami at-Tirmidhi 745',
);
const _Source _white = (ar: 'النسائي، برقم 2424', en: "Sunan an-Nasa'i 2424");
const _Source _dawud = (ar: 'البخاري، برقم 1976', en: 'Sahih al-Bukhari 1976');
const _Source _friday = (ar: 'البخاري، برقم 1985', en: 'Sahih al-Bukhari 1985');
const _Source _endless = (
  ar: 'البخاري، برقم 1977',
  en: 'Sahih al-Bukhari 1977',
);
const _Source _beforeRamadan = (
  ar: 'البخاري، برقم 1914',
  en: 'Sahih al-Bukhari 1914',
);
const _Source _forbidden = (
  ar: 'البخاري، برقم 1990، ومسلم، برقم 1141',
  en: 'Sahih al-Bukhari 1990, Sahih Muslim 1141',
);
const _Source _shawwal = (ar: 'مسلم، برقم 1164', en: 'Sahih Muslim 1164');
const _Source _arafah = (
  ar: 'مسلم، برقم 1162، والبخاري، برقم 1988',
  en: 'Sahih Muslim 1162, Sahih al-Bukhari 1988',
);
const _Source _ashura = (
  ar: 'مسلم، برقم 1162 و1134',
  en: 'Sahih Muslim 1162, 1134',
);

/// Chooses the days to fast. Every part can be combined with the others, and
/// the month at the end shows them together.
class FastingPlanScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final plan = ref.watch(settingsProvider.select((s) => s.fasting.plan));
    final today = ref.watch(todayProvider);
    final firstWeekday = ref.watch(
      settingsProvider.select((s) => s.display.firstWeekday),
    );
    final cautions = plan.cautions(today, ref.watch(hijriLookupProvider));
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    void set(FastingPlan value) =>
        ref.change((s) => s.copyWith(fasting: s.fasting.copyWith(plan: value)));
    String about(_Source source, [String? hint]) => [
      if (hint != null) format.digits(hint),
      format.digits(isArabic ? source.ar : source.en),
    ].join('\n');
    Widget day(FastDay day, String title, [String? about]) => SettingSwitch(
      title: title,
      subtitle: about,
      value: plan.days.contains(day),
      onChanged: (on) => set(
        plan.copyWith(
          days: on ? {...plan.days, day} : plan.days.difference({day}),
        ),
      ),
    );

    final every = plan.everyOtherDay;
    final startsToday = every != null && today.differenceInDays(every).isEven;
    const pair = FastingPlan.mondayThursday;
    return ScrollPage(
      title: l10n.fastingDays,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: DefaultTextStyle.merge(
                    style: Theme.of(context).textTheme.titleMedium,
                    child: const _NextFast(),
                  ),
                ),
                SettingsColumn(
                  children: [
                    SettingsHeading(l10n.repeatWeekly),
                    SettingSwitch(
                      title: l10n.fastMondayThursday,
                      subtitle: about(_mondayThursday),
                      value: plan.weekdays.containsAll(pair),
                      onChanged: (on) => set(
                        plan.copyWith(
                          weekdays: on
                              ? {...plan.weekdays, ...pair}
                              : plan.weekdays.difference(pair),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (var i = 0; i < 7; i++)
                            if ((firstWeekday - 1 + i) % 7 + 1
                                case final weekday)
                              FilterChip(
                                label: Text(
                                  format.weekdayShort(weekday),
                                  semanticsLabel: format.weekdayLong(weekday),
                                ),
                                selected: plan.weekdays.contains(weekday),
                                onSelected: (on) => set(
                                  plan.copyWith(
                                    weekdays: on
                                        ? {...plan.weekdays, weekday}
                                        : plan.weekdays.difference({weekday}),
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                    if (plan.isEveryDay)
                      Text(about(_endless, l10n.fastEveryDayHint))
                    else if (plan.hasLoneFriday)
                      Text(about(_friday, l10n.fastFridayHint)),
                    SettingSwitch(
                      title: l10n.fastDawud,
                      subtitle: about(_dawud, l10n.fastDawudHint),
                      value: every != null,
                      onChanged: (on) => set(
                        plan.copyWith(
                          everyOtherDay: () => on ? today.addDays(1) : null,
                        ),
                      ),
                    ),
                    if (every != null)
                      _EveryOtherDay(
                        startsToday: startsToday,
                        onChanged: ({required startsToday}) => set(
                          plan.copyWith(
                            everyOtherDay: () =>
                                startsToday ? today : today.addDays(1),
                          ),
                        ),
                      ),
                    SettingsHeading(l10n.repeatMonthly),
                    day(
                      FastDay.whiteDays,
                      l10n.fastWhiteDays,
                      about(_white, l10n.fastWhiteDaysHint),
                    ),
                    SettingsHeading(l10n.repeatYearly),
                    day(FastDay.ramadan, l10n.hijriMonth9),
                    day(
                      FastDay.shawwal,
                      l10n.fastShawwal,
                      about(_shawwal, l10n.fastShawwalHint),
                    ),
                    day(
                      FastDay.arafah,
                      l10n.eventArafah,
                      about(_arafah, l10n.fastArafahHint),
                    ),
                    day(FastDay.ashura, l10n.fastAshura, about(_ashura)),
                    SettingsHeading(l10n.fastDayByDay),
                    Text(l10n.fastDayByDayHint),
                    _DayByDay(plan: plan, onChanged: set),
                    for (final caution in cautions)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(switch (caution) {
                          FastCaution.loneFriday => about(
                            _friday,
                            l10n.fastFridayHint,
                          ),
                          FastCaution.beforeRamadan => about(
                            _beforeRamadan,
                            l10n.fastBeforeRamadanHint,
                          ),
                        }),
                      ),
                    if (plan.changes.isNotEmpty)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          onPressed: () => set(plan.copyWith(changes: {})),
                          icon: const Icon(Icons.undo_outlined),
                          label: Text(l10n.fastUndoDays),
                        ),
                      ),
                    Text(about(_forbidden, l10n.fastingDaysHint)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Which of the next two days is one of fasting. The rest follows from it.
class _EveryOtherDay extends StatelessWidget {
  const new({required this.startsToday, required this.onChanged});

  final bool startsToday;
  final void Function({required bool startsToday}) onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(l10n.fasting, style: Theme.of(context).textTheme.bodyLarge),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: true, label: Text(l10n.inDays(0))),
                ButtonSegment(value: false, label: Text(l10n.inDays(1))),
              ],
              selected: {startsToday},
              onSelectionChanged: (picked) =>
                  onChanged(startsToday: picked.single),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayByDay extends ConsumerStatefulWidget {
  const new({required this.plan, required this.onChanged});

  final FastingPlan plan;
  final ValueChanged<FastingPlan> onChanged;

  @override
  ConsumerState<_DayByDay> createState() => _DayByDayState();
}

class _DayByDayState extends ConsumerState<_DayByDay> {
  int _offset = 0;
  bool _forward = true;

  @override
  Widget build(BuildContext context) {
    final today = ref.watch(todayProvider);
    return MonthGrid(
      offset: _offset,
      forward: _forward,
      onShow: (offset) => setState(() {
        _forward = offset > _offset;
        _offset = offset;
      }),
      day: (date) {
        final hijri = ref.watch(hijriOfDayProvider(date));
        return _Day(
          date: date,
          hijri: hijri,
          isPlanned: widget.plan.includes(date, hijri),
          isToday: date == today,
          onTap: date.compareTo(today) < 0 || FastingPlan.isForbidden(hijri)
              ? null
              : () {
                  unawaited(HapticFeedback.selectionClick());
                  widget.onChanged(
                    widget.plan.toggled(date, hijri, today: today),
                  );
                },
        );
      },
    );
  }
}

class _Day extends ConsumerWidget {
  const new({
    required this.date,
    required this.hijri,
    required this.isPlanned,
    required this.isToday,
    required this.onTap,
  });

  final CivilDate date;
  final HijriDate? hijri;
  final bool isPlanned;
  final bool isToday;

  /// Null on days that have passed or are never fasted.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final color = onTap == null
        ? colors.onSurface.withValues(alpha: 0.38)
        : isPlanned
        ? colors.onPrimaryContainer
        : colors.onSurface;
    return Semantics(
      button: true,
      enabled: onTap != null,
      selected: isPlanned,
      excludeSemantics: true,
      onTap: onTap,
      label: [
        format.fullDate(date),
        if (hijri case final hijri?) format.hijri(hijri),
        if (FastingPlan.isForbidden(hijri))
          context.l10n.noFastingDay
        else if (isPlanned)
          context.l10n.fasting,
      ].join(', '),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          animationDuration: Motion.of(context, Motion.short),
          color: isPlanned
              ? colors.primaryContainer.withValues(
                  alpha: onTap == null ? 0.38 : 1,
                )
              : colors.primaryContainer.withValues(alpha: 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: isToday
                ? BorderSide(color: colors.primary, width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    format.digits(date.day),
                    style: theme.textTheme.titleMedium?.copyWith(color: color),
                  ),
                  if (FastingPlan.isForbidden(hijri))
                    Icon(Icons.block_outlined, size: 16, color: color)
                  else if (hijri case final hijri?)
                    Text(
                      format.digits(hijri.day),
                      style: theme.textTheme.bodySmall?.copyWith(color: color),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
