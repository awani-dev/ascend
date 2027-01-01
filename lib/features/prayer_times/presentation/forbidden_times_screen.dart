import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/hadith.dart';
import 'package:ascend/core/open_link.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/row_group.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_bar.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether voluntary prayers are allowed now, the forbidden times of the day,
/// which prayers are allowed in them, and where the schools differ. The
/// positions are those of the Kuwaiti Encyclopedia of Fiqh, 7:180 to 183, and
/// of dorar.net/feqhia/1306, 1309 and 1312.
class ForbiddenTimesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final day = ref
        .watch(prayerScheduleProvider)
        ?.day(ref.watch(todayProvider))
        .valueOrNull;
    return ScrollPage(
      title: l10n.forbiddenTimes,
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (day != null && day.forbidden.isNotEmpty) ...[
              _NowCard(day),
              const SizedBox(height: Space.md),
              _Times(day),
            ],
            SettingsHeading(l10n.whichPrayersAllowed),
            RowGroup(
              children: [
                _Ruling(
                  title: l10n.todaysAsr,
                  note: l10n.todaysAsrNote,
                  allowedBy: l10n.allFourSchools,
                  hadith: const _Hadith.bukhari(579),
                ),
                _Ruling(
                  title: l10n.funeralAfterFajrAsr,
                  note: l10n.funeralNote,
                  allowedBy: l10n.allFourSchools,
                ),
                _Ruling(
                  title: l10n.missedPrayer,
                  note: l10n.missedPrayerNote,
                  allowedBy: l10n.schoolsButHanafi,
                  refused: l10n.notAtThreeTimes,
                  refusedBy: l10n.schoolHanafi,
                  hadith: const _Hadith.bukhari(597),
                ),
                _Ruling(
                  title: l10n.prayerWithReason,
                  note: l10n.prayerWithReasonNote,
                  allowedBy: l10n.shafiiAndOthers,
                  refusedBy: l10n.schoolsButShafii,
                  hadith: const _Hadith.bukhari(444),
                ),
                _Ruling(
                  title: l10n.otherVoluntary,
                  note: l10n.otherVoluntaryNote,
                  refusedBy: l10n.allFourSchools,
                ),
              ],
            ),
            const SettingsBreak(),
            RowGroup(
              children: [
                _MoreRow(
                  icon: Icons.alt_route_outlined,
                  title: l10n.forbiddenExceptions,
                  children: [
                    Text(l10n.middayMaliki),
                    Text(l10n.meccaExceptions),
                  ],
                ),
                _MoreRow(
                  icon: Icons.help_outline_outlined,
                  title: l10n.whyForbidden,
                  children: [
                    Text(l10n.whyForbiddenText),
                    const _Hadith.muslim(832),
                  ],
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
              child: HintText(l10n.forbiddenSummaryNote),
            ),
          ],
        ),
      ],
    );
  }
}

/// The answer for this minute, and the day around it.
class _NowCard extends ConsumerWidget {
  const new(this.day);
  final PrayerDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final zone = ref.watch(prayerScheduleProvider)!.place.zoneId;
    final now = ref.watch(forbiddenNowProvider);
    final next = ref.watch(nextForbiddenProvider);
    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.lg,
          children: [
            Row(
              spacing: Space.lg,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: ShapeDecoration(
                    color: colors.primary,
                    shape: MaterialShapeBorder(
                      shape: now == null
                          ? MaterialShapes.cookie9Sided
                          : MaterialShapes.circle,
                    ),
                  ),
                  child: Icon(
                    now == null ? Icons.check_outlined : Icons.block_outlined,
                    size: 32,
                    color: colors.onPrimary,
                  ),
                ),
                Expanded(
                  child: Text(
                    now != null
                        ? l10n.noVoluntaryUntil(format.time(now.until, zone))
                        : next != null
                        ? l10n.voluntaryUntil(format.time(next, zone))
                        : l10n.forbiddenTimes,
                    style: titleStyle(theme.textTheme.titleLarge)
                        ?.copyWith(color: colors.onPrimaryContainer),
                  ),
                ),
              ],
            ),
            ForbiddenBar(day: day, now: ref.watch(nowProvider)),
          ],
        ),
      ),
    );
  }
}

/// The times of [day] without voluntary prayers: the three of Muslim 831, and
/// the two that begin once Fajr and Asr are prayed.
class _Times extends ConsumerWidget {
  const new(this.day);
  final PrayerDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final now = ref.watch(forbiddenNowProvider)?.window;
    final zone = ref.watch(prayerScheduleProvider)!.place.zoneId;
    String time(DateTime at) => format.time(at, zone);
    return RowGroup(
      selected: now == null ? null : day.forbidden.indexOf(now),
      children: [
        for (final window in day.forbidden)
          _TimeRow(
            moment: switch (window.time) {
              ForbiddenTime.afterFajr => DayMoment.fajr,
              ForbiddenTime.sunrise => DayMoment.sunrise,
              ForbiddenTime.noon => DayMoment.dhuhr,
              ForbiddenTime.afterAsr => DayMoment.asr,
              ForbiddenTime.sunset => DayMoment.maghrib,
            },
            name: switch (window.time) {
              ForbiddenTime.afterFajr => l10n.afterFajrPrayer,
              ForbiddenTime.sunrise => l10n.sunrise,
              ForbiddenTime.noon => l10n.sunHighest,
              ForbiddenTime.afterAsr => l10n.afterAsrPrayer,
              ForbiddenTime.sunset => l10n.sunset,
            },
            // Nobody knows when exactly the user has prayed.
            time: switch (window.time.after) {
              Prayer.fajr => l10n.untilTime(time(day[Prayer.sunrise])),
              Prayer.asr => l10n.untilTime(time(day[Prayer.maghrib])),
              _ => '${time(window.start)} – ${time(window.end)}',
            },
            isNow: window == now,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.md,
            Space.lg,
            Space.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HintText(l10n.forbiddenMinutesHint),
              const Wrap(
                spacing: Space.lg,
                children: [_Hadith.muslim(831), _Hadith.bukhari(586)],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimeRow extends StatelessWidget {
  const new({
    required this.moment,
    required this.name,
    required this.time,
    required this.isNow,
  });

  final DayMoment moment;
  final String name;
  final String time;
  final bool isNow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      color: isNow ? theme.colorScheme.onSecondaryContainer : null,
    );
    return MergeSemantics(
      child: Semantics(
        selected: isNow,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          child: Row(
            spacing: Space.md,
            children: [
              MomentSymbol(moment, isMarked: isNow),
              Expanded(
                child: NameAndTime(
                  name: Text(name, style: style),
                  time: Text(
                    time,
                    style: style?.copyWith(fontFeatures: tabularFigures),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One kind of prayer, and who allows it in the forbidden times. A tap tells
/// more, with the hadith.
class _Ruling extends StatelessWidget {
  const new({
    required this.title,
    required this.note,
    this.allowedBy,
    this.refusedBy,
    this.refused,
    this.hadith,
  });

  final String title;
  final String note;
  final String? allowedBy;
  final String? refusedBy;

  /// Where it is only refused at some of the times.
  final String? refused;
  final Widget? hadith;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final positions = [
      if (allowedBy case final who?)
        _Position(Icons.check_outlined, l10n.isAllowed, who),
      if (refusedBy case final who?)
        _Position(Icons.block_outlined, refused ?? l10n.isNotAllowed, who),
    ];
    return _MoreRow(
      icon: refusedBy == null
          ? Icons.check_outlined
          : allowedBy == null
          ? Icons.block_outlined
          : Icons.rule_outlined,
      title: title,
      subtitle: [for (final it in positions) '${it.position}: ${it.who}'],
      children: [...positions, HintText(note), ?hadith],
    );
  }
}

/// A row that opens a sheet with [children].
class _MoreRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.children,
    this.subtitle = const [],
  });

  final IconData icon;
  final String title;
  final List<String> subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: IconBadge(icon),
    title: Text(title),
    subtitle: subtitle.isEmpty ? null : Text(subtitle.join('\n')),
    trailing: choiceIcon,
    onTap: () => unawaited(
      showSheet<void>(
        context,
        (_) => PartSheet(
          title: title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.md,
            children: children,
          ),
        ),
      ),
    ),
  );
}

/// What some of the schools hold, and which ones.
class _Position extends StatelessWidget {
  const new(this.icon, this.position, this.who);
  final IconData icon;
  final String position;
  final String who;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Row(
        spacing: Space.md,
        children: [
          IconBadge(icon),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(position, style: text.titleMedium),
                Text(who, style: text.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The hadith in one line. Its book tells the grade, and a tap opens it.
class _Hadith extends ConsumerWidget {
  const new bukhari(this.number) : isMuslim = false;
  const new muslim(this.number) : isMuslim = true;

  final int number;
  final bool isMuslim;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reference = isMuslim
        ? HadithReference.muslim(number)
        : HadithReference.bukhari(number);
    final source = context.languageCode == 'ar'
        ? '${isMuslim ? 'صحيح مسلم' : 'صحيح البخاري'}، برقم $number'
        : 'Sahih ${isMuslim ? 'Muslim' : 'al-Bukhari'} $number';
    return Tooltip(
      message: context.l10n.openSource,
      child: TextButton.icon(
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () => unawaited(openLink(context, ref, reference.link)),
        icon: const Icon(Icons.verified_outlined, size: 20),
        label: Text(ref.formatter(context).digits(source)),
      ),
    );
  }
}
