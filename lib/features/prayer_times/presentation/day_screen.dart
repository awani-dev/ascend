import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/turn_row.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every time of one day with its bell, the way to other days, and the times
/// when prayer is forbidden. It follows the next prayer, so after Isha it shows
/// tomorrow, until another day is chosen.
class DayScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends ConsumerState<DayScreen> {
  CivilDate? _chosen;
  bool _forward = true;

  /// The day as plain text, to send to someone.
  String _asText(PrayerDay day) {
    final format = ref.formatter(context);
    final place = ref.read(prayerScheduleProvider)!.place;
    final hijri = ref.read(hijriOfDayProvider(day.date));
    return [
      '${context.l10n.prayerTimes} · ${place.nameFor(context.languageCode)}',
      format.fullDate(day.date),
      if (hijri != null) format.hijri(hijri),
      '',
      for (final prayer in Prayer.values)
        '${format.prayer(prayer)}: ${format.time(day[prayer], place.zoneId)}',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final own =
        ref.watch(prayerPositionProvider.select((p) => p?.next.day)) ?? today;
    final date = _chosen ?? own;
    final schedule = ref.watch(prayerScheduleProvider);
    final day = schedule?.day(date).valueOrNull;
    void show(CivilDate chosen) => setState(() {
      _forward = chosen.compareTo(date) > 0;
      _chosen = chosen == own ? null : chosen;
    });
    return ScrollPage(
      title: l10n.prayerTimes,
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            if (schedule == null)
              EmptyState.place(text: l10n.locationNeeded)
            else ...[
              _DayHeader(
                date: date,
                own: own,
                onShow: show,
                onReturn: _chosen == null ? null : () => show(own),
              ),
              SlideSwitcher(
                forward: _forward,
                child: Column(
                  key: ValueKey(date),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: day == null
                            ? Padding(
                                padding: const EdgeInsets.all(24),
                                child: Center(
                                  child: Text(l10n.timesUnavailable),
                                ),
                              )
                            : _Times(day),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () => unawaited(context.push('/month')),
                            child: Text(l10n.monthTable),
                          ),
                          if (day != null)
                            TextButton.icon(
                              onPressed: () =>
                                  unawaited(shareText(_asText(day))),
                              icon: const Icon(Icons.share_outlined),
                              label: Text(l10n.share),
                            ),
                        ],
                      ),
                    ),
                    if (day != null && day.forbidden.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ForbiddenTimesCard(day),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// The day on show, with a step to the one before and after.
class _DayHeader extends ConsumerWidget {
  const new({
    required this.date,
    required this.own,
    required this.onShow,
    required this.onReturn,
  });

  final CivilDate date;

  /// The day of the next prayer, which is today or tomorrow.
  final CivilDate own;
  final ValueChanged<CivilDate> onShow;

  /// Goes back to [own]. Null while that is on show.
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final hijri = ref.watch(hijriOfDayProvider(date));
    final today = ref.watch(todayProvider);
    final daysAway = date.differenceInDays(today);
    final isNear = daysAway == 0 || daysAway == 1;
    final text = Theme.of(context).textTheme;
    final accent = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: TurnRow(
        previous: l10n.previousDay,
        next: l10n.nextDay,
        onTurn: (by) => onShow(date.addDays(by)),
        child: InkWell(
          borderRadius: Corners.badge,
          onTap: onReturn,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                Text(
                  isNear ? l10n.inDays(daysAway) : format.fullDate(date),
                  style: text.titleMedium,
                  textAlign: TextAlign.center,
                ),
                Text(
                  isNear
                      ? format.fullDate(date)
                      : hijri == null
                      ? ''
                      : format.hijri(hijri),
                  style: text.bodySmall,
                  textAlign: TextAlign.center,
                ),
                if (onReturn != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Icon(Icons.today_outlined, size: 18, color: accent),
                        Flexible(
                          child: Text(
                            l10n.inDays(own.differenceInDays(today)),
                            style: text.labelLarge?.copyWith(color: accent),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The times of [day], on one line, and a button for those that are no prayer.
class _Times extends ConsumerWidget {
  const new(this.day);
  final PrayerDay day;

  void _show(BuildContext context, WidgetRef ref, {required bool others}) {
    ref.change(
      (s) => s.copyWith(display: s.display.copyWith(showsOtherTimes: others)),
    );
    final notifications = ref.read(settingsProvider).notifications;
    if (!others &&
        notifications.enabled &&
        const [
          ExtraTime.duha,
          ExtraTime.midnight,
          ExtraTime.lastThird,
        ].any(notifications.hasReminder)) {
      ScaffoldMessenger.of(context).say(context.l10n.remindersStay);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hasOthers = ref.watch(
      settingsProvider.select((s) => s.display.showsOtherTimes),
    );
    return EaseSize(
      alignment: Alignment.topCenter,
      child: Column(
        children: [
          for (final prayer in Prayer.values) ...[
            PrayerRow(
              day: day,
              prayer: prayer,
              isLast: !hasOthers && prayer == Prayer.isha,
            ),
            if (hasOthers && prayer == Prayer.sunrise)
              if (day.duha case (:final start, :final end))
                ExtraTimeRow(time: ExtraTime.duha, at: start, until: end),
          ],
          if (hasOthers) ...[
            ExtraTimeRow(time: ExtraTime.midnight, at: day.midnight),
            ExtraTimeRow(time: ExtraTime.lastThird, at: day.lastThird),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => _show(context, ref, others: !hasOthers),
              icon: Icon(
                hasOthers
                    ? Icons.expand_less_outlined
                    : Icons.expand_more_outlined,
              ),
              label: Text(
                hasOthers
                    ? l10n.onlyPrayers
                    : [l10n.duha, l10n.midnight, l10n.lastThird].join(' · '),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
