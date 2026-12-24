import 'dart:async';
import 'dart:math';

import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:ascend/features/prayer_times/presentation/moment_icon.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Every time of one day with its bell, the way to other days, and the times
/// when prayer is forbidden. It follows the next prayer, so after Isha it shows
/// tomorrow, until another day is chosen.
class DayTimes extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<DayTimes> createState() => _DayTimesState();
}

class _DayTimesState extends ConsumerState<DayTimes> {
  CivilDate? _chosen;
  bool _forward = true;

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
    final today = ref.watch(todayProvider);
    final own = ref.watch(positionProvider.select((p) => p?.next.day)) ?? today;
    final date = _chosen ?? own;
    final day = ref.watch(scheduleProvider)?.day(date).valueOrNull;
    return Column(
      children: [
        _DayHeader(
          date: date,
          onShow: (chosen) => setState(() {
            _forward = chosen.compareTo(date) > 0;
            _chosen = chosen == own ? null : chosen;
          }),
          onReturn: _chosen == null
              ? null
              : () => setState(() {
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
                  child: day == null
                      ? Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(l10n.timesUnavailable),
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
                        onPressed: () => unawaited(shareText(_asText(day))),
                        icon: const Icon(Icons.share_outlined),
                        label: Text(l10n.share),
                      ),
                  ],
                ),
              ),
              if (day != null && day.forbidden.isNotEmpty) ...[
                const SizedBox(height: 8),
                ForbiddenTimes(day),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// The day on show, with a step to the one before and after.
class _DayHeader extends ConsumerWidget {
  const new({required this.date, required this.onShow, required this.onReturn});

  final CivilDate date;
  final ValueChanged<CivilDate> onShow;

  /// Goes back to the day of the next prayer. Null while that is on show.
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final hijri = ref.watch(hijriOfDayProvider(date));
    final daysAway = date.differenceInDays(ref.watch(todayProvider));
    final isNear = daysAway == 0 || daysAway == 1;
    final text = Theme.of(context).textTheme;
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
    final time = ref
        .formatter(context)
        .time(at, ref.watch(scheduleProvider)!.place.zoneId);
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

/// The bell of [prayer] on [date] only. After that day the settings count
/// again.
class _Bell extends ConsumerWidget {
  const new({required this.prayer, required this.date, required this.color});

  final Prayer prayer;
  final CivilDate date;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final today = ref.watch(todayProvider);
    final daysAway = date.differenceInDays(today);
    return _BellButton(
      name: format.prayer(prayer),
      when: daysAway <= 1
          ? context.l10n.inDays(daysAway)
          : format.shortDate(date),
      mode: ref.watch(
        settingsProvider.select((s) => s.notifications.bell(date, prayer)),
      ),
      silentName: context.l10n.deliverySilent,
      vibration: (settings) => settings.ruleFor(prayer).vibration,
      change: (settings, mode) =>
          settings.withBell(date, prayer, mode, today: today),
      color: color,
    );
  }
}

/// The bell of [time] for every day. These reminders are off until wanted.
class _ExtraBell extends ConsumerWidget {
  const new({required this.time, required this.color});

  final ExtraTime time;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _BellButton(
    name: ref.formatter(context).extra(time),
    when: context.l10n.everyDay,
    mode: ref.watch(
      settingsProvider.select((s) => s.notifications.extraBell(time)),
    ),
    silentName: context.l10n.off,
    // The switch that makes every reminder vibrate leaves no sound here.
    hasSound: !ref.watch(
      settingsProvider.select((s) => s.notifications.vibrateOnly),
    ),
    vibration: (settings) => settings.extraRule(time).vibration,
    change: (settings, mode) => settings.withExtraBell(time, mode),
    color: color,
  );
}

/// Each tap goes on from sound to vibration to silence, and says so.
class _BellButton extends ConsumerWidget {
  const new({
    required this.name,
    required this.when,
    required this.mode,
    required this.silentName,
    required this.vibration,
    required this.change,
    required this.color,
    this.hasSound = true,
  });

  final String name;
  final String when;
  final BellMode mode;
  final String silentName;
  final bool hasSound;
  final ReminderVibration Function(NotificationSettings) vibration;
  final NotificationSettings Function(NotificationSettings, BellMode) change;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final device = ref.watch(servicesProvider).device;
    // On iPhone the system alone decides about vibration.
    final canVibrate =
        device.isAndroid && (ref.watch(canVibrateProvider).value ?? true);
    final modes = [
      if (hasSound) BellMode.sound,
      if (canVibrate) BellMode.vibrate,
      BellMode.silent,
    ];
    final next = modes[(modes.indexOf(mode) + 1) % modes.length];
    String describe(BellMode mode) => [
      name,
      switch (mode) {
        BellMode.sound => l10n.deliveryStandard,
        BellMode.vibrate => l10n.deliveryVibrate,
        BellMode.silent => silentName,
      },
      when,
    ].join(' · ');
    return IconButton(
      tooltip: describe(mode),
      onPressed: () {
        final settings = ref.read(settingsProvider).notifications;
        unawaited(
          ref
              .read(settingsProvider.notifier)
              .change(
                (s) => s.copyWith(notifications: change(s.notifications, next)),
              ),
        );
        // Lets the user feel what will come.
        if (next == BellMode.vibrate) {
          unawaited(device.previewVibration(vibration(settings).orNormal));
        }
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 2),
              content: Text(describe(next)),
            ),
          );
      },
      icon: _BellIcon(mode: mode, color: color),
    );
  }
}

class _BellIcon extends StatelessWidget {
  const new({required this.mode, required this.color});
  final BellMode mode;
  final Color color;

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    data: IconThemeData(color: color),
    child: AnimatedSwitcher(
      duration: Motion.of(context, Motion.medium),
      // The new icon swings and comes to rest.
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: AnimatedBuilder(
          animation: animation,
          builder: (_, child) => Transform.rotate(
            angle: sin(animation.value * 4 * pi) * (1 - animation.value) * 0.3,
            alignment: const Alignment(0, -0.7),
            child: child,
          ),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey(mode),
        child: switch (mode) {
          BellMode.sound => const DrawnIcon(Glyph.bell),
          BellMode.vibrate => const Icon(Icons.vibration_outlined),
          BellMode.silent => const DrawnIcon(Glyph.bellSilent),
        },
      ),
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
