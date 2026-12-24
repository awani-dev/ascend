import 'dart:async';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_day_by_day.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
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
    final today = ref.watch(todayProvider);
    final firstWeekday = ref.watch(
      settingsProvider.select((s) => s.display.firstWeekday),
    );
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    void edit(FastingPlan Function(FastingPlan plan) change) => ref.change(
      (s) =>
          s.copyWith(fasting: s.fasting.copyWith(plan: change(s.fasting.plan))),
    );
    String about(_Source source, [String? hint]) => [
      if (hint != null) format.digits(hint),
      format.digits(isArabic ? source.ar : source.en),
    ].join('\n');
    Widget option(
      String title,
      String? about, {
      required bool Function(FastingPlan plan) isOn,
      required FastingPlan Function(FastingPlan plan, bool on) change,
    }) => _Part(
      of: isOn,
      builder: (isOn) => SettingSwitch(
        title: title,
        subtitle: about,
        value: isOn,
        onChanged: (on) => edit((plan) => change(plan, on)),
      ),
    );
    Widget day(FastDay day, String title, [String? about]) => option(
      title,
      about,
      isOn: (plan) => plan.days.contains(day),
      change: (plan, on) => plan.copyWith(
        days: on ? {...plan.days, day} : plan.days.difference({day}),
      ),
    );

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
                    option(
                      l10n.fastMondayThursday,
                      about(_mondayThursday),
                      isOn: (plan) => plan.weekdays.containsAll(pair),
                      change: (plan, on) => plan.copyWith(
                        weekdays: on
                            ? {...plan.weekdays, ...pair}
                            : plan.weekdays.difference(pair),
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
                              _Part(
                                of: (plan) => plan.weekdays.contains(weekday),
                                builder: (isOn) => FilterChip(
                                  label: Text(
                                    format.weekdayShort(weekday),
                                    semanticsLabel: format.weekdayLong(weekday),
                                  ),
                                  selected: isOn,
                                  onSelected: (on) => edit(
                                    (plan) => plan.copyWith(
                                      weekdays: on
                                          ? {...plan.weekdays, weekday}
                                          : plan.weekdays.difference({weekday}),
                                    ),
                                  ),
                                ),
                              ),
                        ],
                      ),
                    ),
                    _Part(
                      of: (plan) => plan.isEveryDay
                          ? about(_endless, l10n.fastEveryDayHint)
                          : plan.hasLoneFriday
                          ? about(_friday, l10n.fastFridayHint)
                          : null,
                      builder: (hint) =>
                          hint == null ? const SizedBox.shrink() : _Hint(hint),
                    ),
                    option(
                      l10n.fastDawud,
                      about(_dawud, l10n.fastDawudHint),
                      isOn: (plan) => plan.everyOtherDay != null,
                      change: (plan, on) => plan.copyWith(
                        everyOtherDay: () => on ? today.addDays(1) : null,
                      ),
                    ),
                    _Part(
                      of: (plan) => plan.everyOtherDay,
                      builder: (first) => first == null
                          ? const SizedBox.shrink()
                          : _EveryOtherDay(
                              startsToday: today.differenceInDays(first).isEven,
                              onChanged: ({required startsToday}) => edit(
                                (plan) => plan.copyWith(
                                  everyOtherDay: () =>
                                      startsToday ? today : today.addDays(1),
                                ),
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
                    FastingDayByDay(edit: edit),
                    _Cautions(about: about),
                    _Part(
                      of: (plan) => plan.changes.isNotEmpty,
                      builder: (hasChanges) => !hasChanges
                          ? const SizedBox.shrink()
                          : Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                onPressed: () => _clearDays(context, ref),
                                icon: const Icon(Icons.undo_outlined),
                                label: Text(l10n.fastUndoDays),
                              ),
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

/// Clears all single days at once, which can be a year of them.
void _clearDays(BuildContext context, WidgetRef ref) {
  final l10n = context.l10n;
  final notifier = ref.read(settingsProvider.notifier);
  final days = ref.read(settingsProvider).fasting.plan.changes;
  void change(FastingPlan Function(FastingPlan plan) edit) => unawaited(
    notifier.change(
      (s) =>
          s.copyWith(fasting: s.fasting.copyWith(plan: edit(s.fasting.plan))),
    ),
  );
  change((plan) => plan.copyWith(changes: {}));
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.fastDaysUndone),
        persist: false,
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => change(
            // Days chosen since then stay.
            (plan) => plan.copyWith(changes: {...days, ...plan.changes}),
          ),
        ),
      ),
    );
}

/// Rebuilds with one piece of the plan, and leaves the rest of the page alone.
class _Part<T> extends ConsumerWidget {
  const new({required this.of, required this.builder, super.key});

  final T Function(FastingPlan plan) of;
  final Widget Function(T part) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      builder(ref.watch(settingsProvider.select((s) => of(s.fasting.plan))));
}

class _Hint extends StatelessWidget {
  const new(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// What speaks against the single days that were added.
class _Cautions extends ConsumerWidget {
  const new({required this.about});
  final String Function(_Source source, [String? hint]) about;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final plan = ref.watch(settingsProvider.select((s) => s.fasting.plan));
    final cautions = plan.cautions(
      ref.watch(todayProvider),
      ref.watch(hijriLookupProvider),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final caution in cautions)
          _Hint(switch (caution) {
            FastCaution.loneFriday => about(_friday, l10n.fastFridayHint),
            FastCaution.beforeRamadan => about(
              _beforeRamadan,
              l10n.fastBeforeRamadanHint,
            ),
          }),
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
