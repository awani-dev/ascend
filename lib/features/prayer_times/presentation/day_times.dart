import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/turn_row.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every time of one day with its bell, and the way to other days. It follows
/// the next prayer, so after Isha it shows tomorrow, until another day is
/// chosen.
class DayTimes extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DayTimes> createState() => _DayTimesState();
}

class _DayTimesState extends ConsumerState<DayTimes> {
  CivilDate? _chosen;
  bool _forward = true;

  /// Home stays open, so another day must not still be there tomorrow.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => setState(() => _chosen = null),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// The day as plain text, to send to someone.
  String _asText(PrayerDay day) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final schedule = ref.read(prayerScheduleProvider)!;
    final notifications = ref.read(settingsProvider).notifications;
    final hijri = ref.read(hijriOfDayProvider(day.date));
    String time(DateTime at) => format.time(at, schedule.place.zoneId);
    return [
      '${l10n.prayerTimes} · ${schedule.place.nameFor(context.languageCode)}',
      format.fullDate(day.date),
      if (hijri != null) format.hijri(hijri),
      '',
      for (final prayer in Prayer.values)
        [
          [
            format.prayer(prayer, weekday: day.date.weekday),
            time(day[prayer]),
          ].join(': '),
          if (notifications.congregation(prayer, day, schedule)
              case final atMosque?)
            if (notifications.isJumuah(prayer, day.date))
              l10n.sermonAt(time(atMosque))
            else
              l10n.iqamaAt(time(atMosque)),
        ].join(' · '),
    ].join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final own =
        ref.watch(prayerPositionProvider.select((p) => p?.next.day)) ?? today;
    final date = _chosen ?? own;
    final day = ref.watch(prayerScheduleProvider)?.day(date).valueOrNull;
    void show(CivilDate chosen) => setState(() {
      _forward = chosen.compareTo(date) > 0;
      _chosen = chosen == own ? null : chosen;
    });
    return Column(
      children: [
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
                  padding: const EdgeInsets.all(Space.sm),
                  child: day == null
                      ? Padding(
                          padding: const EdgeInsets.all(Space.xl),
                          child: Center(child: Text(l10n.timesUnavailable)),
                        )
                      : _Times(day),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: () => unawaited(context.push('/month')),
                      icon: const Icon(Icons.table_rows_outlined),
                      label: Text(l10n.monthTable),
                    ),
                    if (day != null)
                      TextButton.icon(
                        onPressed: () => unawaited(shareText(_asText(day))),
                        icon: const Icon(Icons.share_outlined),
                        label: Text(l10n.share),
                      ),
                  ],
                ),
              ),
            ],
          ),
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
    return TurnRow(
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
              // The date of today stands at the top of home.
              if (daysAway == 1 || !isNear && hijri != null)
                Text(
                  isNear ? format.fullDate(date) : format.hijri(hijri!),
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
        ExtraTime.values.any(notifications.hasReminder)) {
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
            if (hasOthers || prayer.isObligatory)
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
              label: Text(hasOthers ? l10n.onlyPrayers : l10n.otherTimes),
            ),
          ),
        ],
      ),
    );
  }
}
