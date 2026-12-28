import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/format.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/hadith_source.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/open_link.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_day_by_day.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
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
  Widget build(BuildContext context, WidgetRef ref) => Text(
    ref
        .formatter(context)
        .nextFast(ref.watch(nextFastProvider), ref.watch(todayProvider)),
  );
}

/// Where a fast is narrated: the book and the number, in Arabic or English
/// like every other source in the app.
typedef _Source = ({String ar, String en, HadithReference reference});

const _Source _mondayThursday = (
  ar: 'الترمذي، برقم 745',
  en: 'Jami at-Tirmidhi 745',
  reference: HadithReference(
    'sunnah.com/tirmidhi:745',
    grade: HadithGrade.sahih,
    by: HadithScholar.albani,
  ),
);
const _Source _white = (
  ar: 'النسائي، برقم 2424',
  en: "Sunan an-Nasa'i 2424",
  reference: HadithReference(
    'sunnah.com/nasai:2424',
    grade: HadithGrade.hasan,
    by: HadithScholar.albani,
  ),
);
const _Source _dawud = (
  ar: 'البخاري، برقم 1976',
  en: 'Sahih al-Bukhari 1976',
  reference: HadithReference.bukhari(1976),
);
const _Source _friday = (
  ar: 'البخاري، برقم 1985',
  en: 'Sahih al-Bukhari 1985',
  reference: HadithReference.bukhari(1985),
);
const _Source _endless = (
  ar: 'البخاري، برقم 1977',
  en: 'Sahih al-Bukhari 1977',
  reference: HadithReference.bukhari(1977),
);
const _Source _beforeRamadan = (
  ar: 'البخاري، برقم 1914',
  en: 'Sahih al-Bukhari 1914',
  reference: HadithReference.bukhari(1914),
);
const _Source _forbidden = (
  ar: 'البخاري، برقم 1990، ومسلم، برقم 1141',
  en: 'Sahih al-Bukhari 1990, Sahih Muslim 1141',
  reference: HadithReference.bukhari(1990),
);
const _Source _shawwal = (
  ar: 'مسلم، برقم 1164',
  en: 'Sahih Muslim 1164',
  reference: HadithReference.muslim(1164),
);
const _Source _arafah = (
  ar: 'مسلم، برقم 1162، والبخاري، برقم 1988',
  en: 'Sahih Muslim 1162, Sahih al-Bukhari 1988',
  reference: HadithReference.muslim(1162),
);
const _Source _ashura = (
  ar: 'مسلم، برقم 1162 و1134',
  en: 'Sahih Muslim 1162, 1134',
  reference: HadithReference.muslim(1162),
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
    String about(_Source source, [String? hint]) =>
        _about(context, format, source, hint);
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
                    _PlanSwitch(
                      l10n.fastMondayThursday,
                      about(_mondayThursday),
                      isOn: (plan) => plan.weekdays.containsAll(pair),
                      change: (plan, on) => plan.copyWith(
                        weekdays: on
                            ? {...plan.weekdays, ...pair}
                            : plan.weekdays.difference(pair),
                      ),
                    ),
                    const _Weekdays(),
                    _PlanPart(
                      of: (plan) => plan.isEveryDay
                          ? (l10n.fastEveryDayHint, _endless)
                          : plan.hasLoneFriday
                          ? (l10n.fastFridayHint, _friday)
                          : null,
                      builder: (hint) => hint == null
                          ? const SizedBox.shrink()
                          : _Hint(hint.$1, hint.$2),
                    ),
                    _PlanSwitch(
                      l10n.fastDawud,
                      about(_dawud, l10n.fastDawudHint),
                      isOn: (plan) => plan.everyOtherDay != null,
                      change: (plan, on) => plan.copyWith(
                        everyOtherDay: () => on ? today.addDays(1) : null,
                      ),
                    ),
                    const _EveryOtherDay(),
                    SettingsHeading(l10n.repeatMonthly),
                    _DaySwitch(
                      FastDay.whiteDays,
                      l10n.fastWhiteDays,
                      about(_white, l10n.fastWhiteDaysHint),
                    ),
                    SettingsHeading(l10n.repeatYearly),
                    _DaySwitch(FastDay.ramadan, l10n.hijriMonth9),
                    _DaySwitch(
                      FastDay.shawwal,
                      l10n.fastShawwal,
                      about(_shawwal, l10n.fastShawwalHint),
                    ),
                    _DaySwitch(
                      FastDay.arafah,
                      l10n.eventArafah,
                      about(_arafah, l10n.fastArafahHint),
                    ),
                    _DaySwitch(FastDay.ashura, l10n.fastAshura, about(_ashura)),
                    SettingsHeading(l10n.fastDayByDay),
                    Text(l10n.fastDayByDayHint),
                    const FastingDayByDay(),
                    const _Cautions(),
                    const _ClearDays(),
                    _Hint(l10n.fastingDaysHint, _forbidden),
                    SettingsHeading(l10n.narratedIn),
                    for (final (name, source) in [
                      (l10n.fastMondayThursday, _mondayThursday),
                      (l10n.fastDawud, _dawud),
                      (l10n.fastWhiteDays, _white),
                      (l10n.fastShawwal, _shawwal),
                      (l10n.eventArafah, _arafah),
                      (l10n.fastAshura, _ashura),
                    ])
                      _SourceTile(name, source),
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

/// Opens the hadith about a fast, and says how sure it is.
class _SourceTile extends ConsumerWidget {
  const new(this.name, this.source);

  final String name;
  final _Source source;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    title: Text(_about(context, ref.formatter(context), source)),
    subtitle: Text([name, gradeText(context, source.reference)].join('\n')),
    trailing: Icon(
      Icons.open_in_new_outlined,
      semanticLabel: context.l10n.openSource,
    ),
    onTap: () => unawaited(openLink(context, ref, source.reference.link)),
  );
}

/// What a fast is about, above where it is narrated.
String _about(
  BuildContext context,
  Formatter format,
  _Source source, [
  String? hint,
]) => [
  if (hint != null) format.digits(hint),
  format.digits(_where(context, source)),
].join('\n');

String _where(BuildContext context, _Source source) =>
    context.languageCode == 'ar' ? source.ar : source.en;

/// Rebuilds with one piece of the plan, and leaves the rest of the page alone.
class _PlanPart<T> extends ConsumerWidget {
  const new({required this.of, required this.builder, super.key});

  final T Function(FastingPlan plan) of;
  final Widget Function(T part) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      builder(ref.watch(settingsProvider.select((s) => of(s.fasting.plan))));
}

/// Adds something to the plan or takes it out.
class _PlanSwitch extends ConsumerWidget {
  const new(this.title, this.about, {required this.isOn, required this.change});

  final String title;
  final String? about;
  final bool Function(FastingPlan plan) isOn;
  final FastingPlan Function(FastingPlan plan, bool on) change;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _PlanPart(
    of: isOn,
    builder: (isOn) => SettingSwitch(
      title: title,
      subtitle: about,
      value: isOn,
      onChanged: (on) => ref
          .read(settingsProvider.notifier)
          .changePlan((plan) => change(plan, on)),
    ),
  );
}

class _DaySwitch extends StatelessWidget {
  const new(this.day, this.title, [this.about]);

  final FastDay day;
  final String title;
  final String? about;

  @override
  Widget build(BuildContext context) => _PlanSwitch(
    title,
    about,
    isOn: (plan) => plan.days.contains(day),
    change: (plan, on) => plan.copyWith(
      days: on ? {...plan.days, day} : plan.days.difference({day}),
    ),
  );
}

class _Weekdays extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final weekday in format.display.weekdays)
            _PlanPart(
              of: (plan) => plan.weekdays.contains(weekday),
              builder: (isOn) => FilterChip(
                label: Text(
                  format.weekdayShort(weekday),
                  semanticsLabel: format.weekdayLong(weekday),
                ),
                selected: isOn,
                onSelected: (on) => ref
                    .read(settingsProvider.notifier)
                    .changePlan(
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
    );
  }
}

class _Hint extends ConsumerWidget {
  const new(this.text, this.source);
  final String text;
  final _Source source;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Column(
      crossAxisAlignment: .start,
      spacing: 4,
      children: [
        HintText(ref.formatter(context).digits(text)),
        HadithSource(
          source: _where(context, source),
          reference: source.reference,
        ),
      ],
    ),
  );
}

/// Takes back all single days at once, which can be a year of them.
class _ClearDays extends ConsumerWidget {
  const new();

  void _clear(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(settingsProvider.notifier);
    final days = ref.read(settingsProvider).fasting.plan.changes;
    notifier.changePlan((plan) => plan.copyWith(changes: {}));
    ScaffoldMessenger.of(context).say(
      l10n.fastDaysUndone,
      action: (
        label: l10n.undo,
        onTap: () => notifier.changePlan(
          // Days chosen since then stay.
          (plan) => plan.copyWith(changes: {...days, ...plan.changes}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _PlanPart(
    of: (plan) => plan.changes.isNotEmpty,
    builder: (hasChanges) => !hasChanges
        ? const SizedBox.shrink()
        : Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _clear(context, ref),
              icon: const Icon(Icons.undo_outlined),
              label: Text(context.l10n.fastUndoDays),
            ),
          ),
  );
}

/// What speaks against the single days that were added.
class _Cautions extends ConsumerWidget {
  const new();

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
          switch (caution) {
            FastCaution.loneFriday => _Hint(l10n.fastFridayHint, _friday),
            FastCaution.beforeRamadan => _Hint(
              l10n.fastBeforeRamadanHint,
              _beforeRamadan,
            ),
          },
      ],
    );
  }
}

/// Which of the next two days is one of fasting. The rest follows from it.
class _EveryOtherDay extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = ref.watch(
      settingsProvider.select((s) => s.fasting.plan.everyOtherDay),
    );
    if (first == null) return const SizedBox.shrink();
    final today = ref.watch(todayProvider);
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
              selected: {today.differenceInDays(first).isEven},
              onSelectionChanged: (picked) => ref
                  .read(settingsProvider.notifier)
                  .changePlan(
                    (plan) => plan.copyWith(
                      everyOtherDay: () =>
                          picked.single ? today : today.addDays(1),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
