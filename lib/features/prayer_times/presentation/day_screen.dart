import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/moment_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every time of one day with its bell, and the way to other days. It opens on
/// the day of the next prayer, so after Isha that is tomorrow.
class DayScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends ConsumerState<DayScreen> {
  /// Days away from today.
  late int _offset;
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    final next = ref.read(positionProvider)?.next.day;
    _offset = next?.differenceInDays(ref.read(todayProvider)) ?? 0;
  }

  void _show(int offset) => setState(() {
    _forward = offset > _offset;
    _offset = offset;
  });

  /// The day as plain text, to send to someone.
  String _asText(PrayerDay day) {
    final format = ref.formatter(context);
    final place = ref.read(scheduleProvider)!.place;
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
    final date = ref.watch(todayProvider).addDays(_offset);
    final day = ref.watch(scheduleProvider)?.day(date).valueOrNull;
    return ScrollPage(
      title: l10n.prayerTimes,
      actions: [
        if (day != null)
          IconButton(
            tooltip: l10n.share,
            onPressed: () => unawaited(shareText(_asText(day))),
            icon: const Icon(Icons.share_outlined),
          ),
        const SizedBox(width: 8),
      ],
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DayHeader(date: date, offset: _offset, onShow: _show),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: SlideSwitcher(
                      forward: _forward,
                      child: KeyedSubtree(
                        key: ValueKey(date),
                        child: day == null
                            ? Padding(
                                padding: const EdgeInsets.all(24),
                                child: Text(l10n.timesUnavailable),
                              )
                            : _Times(day),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => unawaited(context.push('/month')),
                  child: Text(l10n.monthTable),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The day on show, with a step to the one before and after.
class _DayHeader extends ConsumerWidget {
  const new({required this.date, required this.offset, required this.onShow});

  final CivilDate date;
  final int offset;
  final ValueChanged<int> onShow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final hijri = ref.watch(hijriOfDayProvider(date));
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: l10n.previousDay,
            onPressed: () => onShow(offset - 1),
            icon: const Icon(Icons.chevron_left_outlined),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: offset == 0 ? null : () => onShow(0),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  children: [
                    Text(
                      offset == 0 ? l10n.today : format.fullDate(date),
                      style: text.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      switch ((offset, hijri)) {
                        (0, _) => format.fullDate(date),
                        (_, final h?) => format.hijri(h),
                        _ => '',
                      },
                      style: text.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.nextDay,
            onPressed: () => onShow(offset + 1),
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
        _PrayerRow(day: day, prayer: prayer),
        if (prayer == Prayer.sunrise)
          if (day.duha case (:final start, :final end))
            _ExtraRow(time: ExtraTime.duha, at: start, until: end),
      ],
      _ExtraRow(time: ExtraTime.midnight, at: day.midnight),
      _ExtraRow(time: ExtraTime.lastThird, at: day.lastThird),
    ],
  );
}

class _PrayerRow extends ConsumerWidget {
  const new({required this.day, required this.prayer});

  final PrayerDay day;
  final Prayer prayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final zone = ref.watch(scheduleProvider)!.place.zoneId;
    final current = ref.watch(positionProvider.select((p) => p?.current));
    final isCurrent = current?.prayer == prayer && current?.day == day.date;
    final next = ref.watch(positionProvider.select((p) => p?.next));
    final isNext = next?.prayer == prayer && next?.day == day.date;
    final notifications = ref.watch(
      settingsProvider.select((s) => s.notifications),
    );
    final today = ref.watch(todayProvider);
    final iqama = notifications.iqamaOffsets[prayer];
    final hasPassed = !ref.watch(
      nowProvider.select((now) => now.isBefore(day[prayer])),
    );
    // Once a prayer has passed today, its bell is for tomorrow's.
    final bellDate = !hasPassed
        ? day.date
        : day.date == today
        ? today.addDays(1)
        : null;
    return _TimeRow(
      moment: DayMoment.ofPrayer(prayer),
      name: format.prayer(prayer),
      at: day[prayer],
      note: iqama == null
          ? null
          : l10n.iqamaAt(
              format.time(day[prayer].add(Minutes(iqama).duration), zone),
            ),
      isCurrent: isCurrent,
      isNext: isNext,
      isMain: prayer.isObligatory,
      isFirst: prayer == Prayer.fajr,
      bell: (color) => prayer == Prayer.sunrise
          ? _ExtraBell(time: ExtraTime.sunrise, color: color)
          : bellDate != null
          ? _Bell(prayer: prayer, date: bellDate, color: color)
          : const SizedBox(width: 48),
    );
  }
}

/// One stop on the line of the day.
class _TimeRow extends ConsumerWidget {
  const new({
    required this.moment,
    required this.name,
    required this.at,
    required this.bell,
    this.note,
    this.isCurrent = false,
    this.isNext = false,
    this.isMain = false,
    this.isFirst = false,
    this.isLast = false,
  });

  final DayMoment moment;
  final String name;
  final DateTime at;
  final Widget Function(Color color) bell;

  /// A second line under the time.
  final String? note;

  /// Whether the day has not gone past the time after this one.
  final bool isCurrent;

  /// The next prayer is the marked one, as in the sky and the widgets.
  final bool isNext;

  /// Whether this is one of the five prayers.
  final bool isMain;
  final bool isFirst;
  final bool isLast;

  static const _glyph = 34.0;
  static const _start = 10.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hasPassed = !ref.watch(nowProvider.select((now) => now.isBefore(at)));
    final foreground = isNext
        ? colors.onPrimaryContainer
        : isMain && !hasPassed
        ? colors.onSurface
        : colors.onSurfaceVariant;
    final style = text.titleMedium?.copyWith(
      color: foreground,
      fontWeight: isNext
          ? FontWeight.w700
          : isMain
          ? FontWeight.w600
          : FontWeight.w400,
    );
    return CustomPaint(
      painter: _LinePainter(
        start: _start + 3 + _glyph / 2,
        rightToLeft: Directionality.of(context) == TextDirection.rtl,
        above: isFirst
            ? null
            : hasPassed
            ? colors.primary
            : colors.outlineVariant,
        below: isLast
            ? null
            : hasPassed && !isCurrent
            ? colors.primary
            : colors.outlineVariant,
      ),
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.long),
        curve: Motion.curve,
        constraints: BoxConstraints(minHeight: isMain ? 60 : 54),
        padding: const EdgeInsetsDirectional.only(start: _start, end: 4),
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: isNext ? 1 : 0),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            // A rim in the card's colour, so the line stops short of it.
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isNext ? null : colors.surfaceContainer,
              ),
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: SizedBox.square(
                  dimension: _glyph,
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(size: 24, color: foreground),
                      child: moment.icon,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _NameAndTime(
                name: Text(name, style: style),
                time: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      ref
                          .formatter(context)
                          .time(at, ref.watch(scheduleProvider)!.place.zoneId),
                      style: style?.copyWith(fontFeatures: tabularFigures),
                    ),
                    if (note != null)
                      Text(
                        note!,
                        style: text.bodySmall?.copyWith(color: foreground),
                      ),
                  ],
                ),
              ),
            ),
            bell(foreground),
          ],
        ),
      ),
    );
  }
}

/// The line that joins one time to the next, bright as far as the day has come.
class _LinePainter extends CustomPainter {
  const new({
    required this.start,
    required this.rightToLeft,
    required this.above,
    required this.below,
  });

  final double start;
  final bool rightToLeft;
  final Color? above;
  final Color? below;

  @override
  void paint(Canvas canvas, Size size) {
    final x = rightToLeft ? size.width - start : start;
    final middle = size.height / 2;
    void draw(Color? color, double from, double to) {
      if (color == null) return;
      canvas.drawLine(
        Offset(x, from),
        Offset(x, to),
        Paint()
          ..color = color
          ..strokeWidth = 2.5,
      );
    }

    draw(above, 0, middle);
    draw(below, middle, size.height);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.above != above ||
      old.below != below ||
      old.start != start ||
      old.rightToLeft != rightToLeft;
}

/// Mutes [prayer] on [date] only, and says which day that is.
class _Bell extends ConsumerWidget {
  const new({required this.prayer, required this.date, required this.color});

  final Prayer prayer;
  final CivilDate date;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final today = ref.watch(todayProvider);
    final muted = ref.watch(
      settingsProvider.select((s) => s.notifications.isMuted(date, prayer)),
    );
    final name = format.prayer(prayer);
    final daysAway = date.differenceInDays(today);
    final when = daysAway <= 1 ? l10n.inDays(daysAway) : format.shortDate(date);
    return IconButton(
      tooltip: muted ? l10n.unmuteOn(name, when) : l10n.muteOn(name, when),
      onPressed: () {
        unawaited(
          ref
              .read(settingsProvider.notifier)
              .change(
                (s) => s.copyWith(
                  notifications: s.notifications.toggleMute(
                    date,
                    prayer,
                    today: today,
                  ),
                ),
              ),
        );
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 2),
              content: Text(
                muted ? l10n.unmutedOn(name, when) : l10n.mutedOn(name, when),
              ),
            ),
          );
      },
      icon: _BellIcon(isOn: !muted, color: color),
    );
  }
}

/// Turns the reminder for [time] on or off for every day.
class _ExtraBell extends ConsumerWidget {
  const new({required this.time, required this.color});

  final ExtraTime time;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final on = ref.watch(
      settingsProvider.select((s) => s.notifications.reminds(time)),
    );
    final name = ref.formatter(context).extra(time);
    return IconButton(
      tooltip: on
          ? l10n.muteOn(name, l10n.everyDay)
          : l10n.unmuteOn(name, l10n.everyDay),
      onPressed: () {
        unawaited(
          ref
              .read(settingsProvider.notifier)
              .change(
                (s) => s.copyWith(
                  notifications: s.notifications.toggleExtra(time),
                ),
              ),
        );
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 2),
              content: Text(
                on
                    ? l10n.mutedOn(name, l10n.everyDay)
                    : l10n.unmutedOn(name, l10n.everyDay),
              ),
            ),
          );
      },
      icon: _BellIcon(isOn: on, color: color),
    );
  }
}

class _BellIcon extends StatelessWidget {
  const new({required this.isOn, required this.color});
  final bool isOn;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: Motion.of(context, Motion.short),
    transitionBuilder: (child, animation) =>
        ScaleTransition(scale: animation, child: child),
    child: Icon(
      isOn ? Icons.notifications_outlined : Icons.notifications_off_outlined,
      key: ValueKey(isOn),
      color: color,
    ),
  );
}

/// A time that is not one of the five prayers.
class _ExtraRow extends ConsumerWidget {
  const new({required this.time, required this.at, this.until});

  final ExtraTime time;
  final DateTime at;
  final DateTime? until;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final zone = ref.watch(scheduleProvider)!.place.zoneId;
    return _TimeRow(
      moment: DayMoment.ofExtra(time),
      name: format.extra(time),
      at: at,
      note: until == null
          ? null
          : context.l10n.untilTime(format.time(until!, zone)),
      isLast: time == ExtraTime.lastThird,
      bell: (color) => _ExtraBell(time: time, color: color),
    );
  }
}

/// The time moves to its own line when large text needs it.
class _NameAndTime extends StatelessWidget {
  const new({required this.name, required this.time});
  final Widget name;
  final Widget time;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      children: [name, time],
    ),
  );
}
