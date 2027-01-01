import 'dart:async';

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
      isNext: isNext,
      isMain: prayer.isObligatory,
      bell: (color) => prayer == Prayer.sunrise
          ? ExtraTimeBell(time: ExtraTime.sunrise, color: color)
          : PrayerBell(prayer: prayer, day: day, color: color),
    );
  }
}

/// One time of the day, which leads to its page.
class _TimeRow extends ConsumerWidget {
  const new({
    required this.subject,
    required this.moment,
    required this.name,
    required this.at,
    required this.bell,
    this.note,
    this.isNext = false,
    this.isMain = false,
  });

  /// Its name in the address of its page.
  final String subject;
  final DayMoment moment;
  final String name;
  final DateTime at;
  final Widget Function(Color color) bell;

  /// A second line under the time.
  final String? note;

  /// The next prayer is the marked one, as in the sky and the widgets.
  final bool isNext;

  /// Whether this is one of the five prayers.
  final bool isMain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final time = ref
        .formatter(context)
        .time(at, ref.watch(prayerScheduleProvider)!.place.zoneId);
    final hasPassed = !ref.watch(nowProvider.select((now) => now.isBefore(at)));
    final foreground = isNext
        ? colors.onSecondaryContainer
        : isMain && !hasPassed
        ? colors.onSurface
        : colors.onSurfaceVariant;
    final style =
        (isMain ? text.bodyLargeEmphasized : text.bodyLarge) ?? text.bodyLarge;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => unawaited(context.push('/prayer/$subject')),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: Space.md,
              end: Space.xs,
            ),
            child: Row(
              children: [
                MomentSymbol(moment, isMarked: isNext),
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
    );
  }
}

/// The sky at one time of the day. The marked one has the shape of a sun.
class MomentSymbol extends StatelessWidget {
  const new(this.moment, {required this.isMarked, super.key});

  static const size = 40.0;

  final DayMoment moment;
  final bool isMarked;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: isMarked ? colors.primary : colors.secondaryContainer,
        shape: isMarked
            ? MaterialShapeBorder(shape: MaterialShapes.cookie9Sided)
            : const CircleBorder(),
      ),
      child: IconTheme.merge(
        data: IconThemeData(
          size: 22,
          color: isMarked ? colors.onPrimary : colors.onSecondaryContainer,
        ),
        child: moment.icon,
      ),
    );
  }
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
      spacing: Space.xs,
      children: [name, time],
    ),
  );
}
