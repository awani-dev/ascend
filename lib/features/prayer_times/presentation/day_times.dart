import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:ascend/features/prayer_times/presentation/time_rows.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// How long the whole day takes to open or close. The user found [Motion.long]
/// too fast here.
const _toggleTime = Duration(milliseconds: 900);

/// The next two times. Opened, every time of one day with its bell, the way to
/// other days, and the times when prayer is forbidden. It follows the next
/// prayer, so after Isha it shows tomorrow, until another day is chosen.
class DayTimes extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DayTimes> createState() => _DayTimesState();
}

class _DayTimesState extends ConsumerState<DayTimes> {
  bool _isOpen = false;

  /// Whether the arrow turns as it appears, which it does not on another day.
  bool _wasToggled = false;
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
  Widget build(BuildContext context) => FadeSwitcher(
    alignment: Alignment.topCenter,
    duration: _toggleTime,
    child: _isOpen
        ? KeyedSubtree(key: const ValueKey(true), child: _wholeDay(context))
        : Card(
            key: const ValueKey(false),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  const _Upcoming(),
                  _Toggle(
                    label: context.l10n.wholeDay,
                    icon: Icons.expand_more_outlined,
                    turns: _wasToggled,
                    onTap: () => setState(() => _isOpen = _wasToggled = true),
                  ),
                ],
              ),
            ),
          ),
  );

  Widget _wholeDay(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final own =
        ref.watch(prayerPositionProvider.select((p) => p?.next.day)) ?? today;
    final date = _chosen ?? own;
    final day = ref.watch(prayerScheduleProvider)?.day(date).valueOrNull;
    return Column(
      children: [
        _DayHeader(
          date: date,
          own: own,
          onShow: (chosen) => setState(() {
            _wasToggled = false;
            _forward = chosen.compareTo(date) > 0;
            _chosen = chosen == own ? null : chosen;
          }),
          onReturn: _chosen == null
              ? null
              : () => setState(() {
                  _wasToggled = false;
                  _forward = own.compareTo(date) > 0;
                  _chosen = null;
                }),
        ),
        SlideSwitcher(
          forward: _forward,
          child: Column(
            key: ValueKey(date),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      if (day == null)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(l10n.timesUnavailable),
                        )
                      else
                        _Times(day),
                      _Toggle(
                        label: l10n.showLess,
                        icon: Icons.expand_less_outlined,
                        turns: _wasToggled,
                        onTap: () => setState(() {
                          _isOpen = false;
                          _wasToggled = true;
                          _chosen = null;
                        }),
                      ),
                    ],
                  ),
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
                        onPressed: () => unawaited(shareText(_asText(day))),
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
    );
  }
}

/// The next prayer and the one after it, which can be tomorrow's.
class _Upcoming extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final next = ref.watch(prayerPositionProvider.select((p) => p?.next));
    final schedule = ref.watch(prayerScheduleProvider);
    if (next == null || schedule == null) return const SizedBox.shrink();
    final rows = [
      for (final date in [next.day, next.day.addDays(1)])
        if (schedule.day(date).valueOrNull case final day?)
          for (final prayer in Prayer.values)
            if (date != next.day || prayer.index >= next.prayer.index)
              PrayerRow(day: day, prayer: prayer, isOnLine: false),
    ];
    return Column(children: rows.take(2).toList());
  }
}

/// Opens or closes the whole day.
class _Toggle extends StatelessWidget {
  const new({
    required this.label,
    required this.icon,
    required this.turns,
    required this.onTap,
  });

  final String label;
  final IconData icon;

  /// Whether the arrow turns over as it appears.
  final bool turns;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: color),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: turns ? 0.5 : 0, end: 0),
                  duration: Motion.of(context, _toggleTime),
                  curve: Motion.curve,
                  builder: (_, turned, child) => Transform.rotate(
                    angle: turned * 2 * math.pi,
                    child: child,
                  ),
                  child: Icon(icon, color: color),
                ),
              ],
            ),
          ),
        ),
      ),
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
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.previousDay,
            onPressed: () => onShow(date.addDays(-1)),
            icon: const Icon(Icons.chevron_left_outlined),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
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
          IconButton(
            tooltip: l10n.nextDay,
            onPressed: () => onShow(date.addDays(1)),
            icon: const Icon(Icons.chevron_right_outlined),
          ),
        ],
      ),
    );
  }
}

/// The times of [day], on one line.
class _Times extends StatelessWidget {
  const new(this.day);
  final PrayerDay day;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final prayer in Prayer.values) ...[
        PrayerRow(day: day, prayer: prayer),
        if (prayer == Prayer.sunrise)
          if (day.duha case (:final start, :final end))
            ExtraTimeRow(time: ExtraTime.duha, at: start, until: end),
      ],
      ExtraTimeRow(time: ExtraTime.midnight, at: day.midnight),
      ExtraTimeRow(time: ExtraTime.lastThird, at: day.lastThird),
    ],
  );
}
