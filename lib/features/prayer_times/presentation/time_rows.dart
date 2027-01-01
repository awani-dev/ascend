import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/presentation/reminder_subject.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/features/prayer_times/presentation/time_bells.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class PrayerRow extends ConsumerWidget {
  const new({required this.day, required this.prayer, super.key});

  final PrayerDay day;
  final Prayer prayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final schedule = ref.watch(prayerScheduleProvider)!;
    final current = ref.watch(prayerPositionProvider.select((p) => p?.current));
    final isCurrent = current?.prayer == prayer && current?.day == day.date;
    final next = ref.watch(prayerPositionProvider.select((p) => p?.next));
    final isNext = next?.prayer == prayer && next?.day == day.date;
    final notifications = ref.watch(
      settingsProvider.select((s) => s.notifications),
    );
    final atMosque = switch (notifications.congregation(
      prayer,
      day,
      schedule,
    )) {
      final at? => format.time(at, schedule.place.zoneId),
      null => null,
    };
    final isJumuah = notifications.isJumuah(prayer, day.date);
    return _TimeRow(
      subject: prayer == Prayer.sunrise
          ? extraSubjectName(ExtraTime.sunrise)
          : isJumuah
          ? jumuahName
          : prayer.name,
      moment: DayMoment.ofPrayer(prayer),
      name: format.prayer(prayer, weekday: day.date.weekday),
      at: day[prayer],
      note: atMosque == null
          ? null
          : isJumuah
          ? l10n.sermonAt(atMosque)
          : l10n.iqamaAt(atMosque),
      isCurrent: isCurrent,
      isNext: isNext,
      isMain: prayer.isObligatory,
      // Sunrise begins the card of the other times.
      isFirst: prayer == Prayer.fajr || prayer == Prayer.sunrise,
      isLast: prayer == Prayer.isha,
      bell: (color) => prayer == Prayer.sunrise
          ? ExtraTimeBell(time: ExtraTime.sunrise, color: color)
          : PrayerBell(prayer: prayer, day: day, color: color),
    );
  }
}

/// One stop on the line of the day, which leads to the page of this time.
class _TimeRow extends ConsumerWidget {
  const new({
    required this.subject,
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

  /// Its name in the address of its page.
  final String subject;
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

  static const _start = Space.sm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final time = ref
        .formatter(context)
        .time(at, ref.watch(prayerScheduleProvider)!.place.zoneId);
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
        start: _start + _Symbol.size / 2,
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
        constraints: BoxConstraints(minHeight: isMain ? 52 : 48),
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: isNext ? 1 : 0),
          borderRadius: Corners.inner,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: Corners.inner,
            onTap: () => unawaited(context.push('/prayer/$subject')),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: _start, end: 4),
              child: Row(
                children: [
                  _Symbol(moment, isNext: isNext),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NameAndTime(
                      // One thing to a screen reader.
                      name: Text(
                        name,
                        semanticsLabel: [name, time, ?note].join(', '),
                        style: style,
                      ),
                      time: ExcludeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              time,
                              style: style?.copyWith(
                                fontFeatures: tabularFigures,
                              ),
                            ),
                            if (note != null)
                              Text(
                                note!,
                                style: text.bodySmall?.copyWith(
                                  color: foreground,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  bell(foreground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The sky at one time of the day, on the line.
class _Symbol extends StatelessWidget {
  const new(this.moment, {required this.isNext});

  static const size = 36.0;

  final DayMoment moment;
  final bool isNext;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: isNext ? colors.primary : colors.secondaryContainer,
      child: IconTheme.merge(
        data: IconThemeData(
          size: 22,
          color: isNext ? colors.onPrimary : colors.onSecondaryContainer,
        ),
        child: moment.icon,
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

/// A time that is not one of the five prayers.
class ExtraTimeRow extends ConsumerWidget {
  const new({required this.time, required this.at, this.until, super.key});

  final ExtraTime time;
  final DateTime at;
  final DateTime? until;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final zone = ref.watch(prayerScheduleProvider)!.place.zoneId;
    return _TimeRow(
      subject: extraSubjectName(time),
      moment: DayMoment.ofExtra(time),
      name: format.extra(time),
      at: at,
      note: until == null
          ? null
          : context.l10n.untilTime(format.time(until!, zone)),
      isLast: time == ExtraTime.lastThird,
      bell: (color) => ExtraTimeBell(time: time, color: color),
    );
  }
}

/// The time moves to its own line when large text needs it.
class NameAndTime extends StatelessWidget {
  const new({required this.name, required this.time, super.key});
  final Widget name;
  final Widget time;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Space.sm,
      children: [name, time],
    ),
  );
}
