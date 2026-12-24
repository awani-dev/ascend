import 'dart:async';
import 'dart:math' as math;

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/fasting/presentation/fasting_line.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The five prayers as a list with the next one marked. What belongs to a
/// prayer stands beside it: the morning athkar at Fajr, the evening athkar at
/// Asr, and the fast at Maghrib. After Isha it shows tomorrow. A tap opens the
/// page with every time and its bell.
class DayList extends ConsumerWidget {
  const new({super.key});

  static final _prayers = [
    for (final prayer in Prayer.values)
      if (prayer.isObligatory) prayer,
  ];

  static const _gap = 12.0;
  static const _side = 16.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = ref.watch(scheduleProvider);
    final next = ref.watch(positionProvider.select((p) => p?.next));
    if (schedule == null || next == null) return const SizedBox.shrink();
    final day = schedule.day(next.day).valueOrNull;
    if (day == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final active = ref.watch(activeAthkarProvider)?.period;
    // The athkar of a day begin at its Fajr. Before that, those of the evening
    // still belong to the day before, so they stand above the list.
    final hasBegun = ref.watch(
      nowProvider.select((now) => !now.isBefore(day[Prayer.fajr])),
    );
    final daysAway = next.day.differenceInDays(ref.watch(todayProvider));

    double width(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final times = {
      for (final prayer in _prayers)
        prayer: (
          name: format.prayer(prayer),
          time: format.time(day[prayer], schedule.place.zoneId),
        ),
    };
    final nameWidth = [
      for (final (:name, time: _) in times.values)
        width(name, _nameStyle(theme.textTheme)),
    ].reduce(math.max);
    final timeWidth = [
      for (final (name: _, :time) in times.values)
        width(time, _timeStyle(theme.textTheme)),
    ].reduce(math.max);
    final noteWidth = [
      for (final text in [l10n.morningAthkar, l10n.eveningAthkar])
        width(text, theme.textTheme.labelLarge),
    ].reduce(math.max);

    Widget athkar(AthkarPeriod period, {required Color color}) => TextButton(
      style: TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      onPressed: () =>
          unawaited(context.push('/read-athkar/${period.categoryId}')),
      child: Text(switch (period) {
        AthkarPeriod.morning => l10n.morningAthkar,
        AthkarPeriod.evening => l10n.eveningAthkar,
      }),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => unawaited(context.push('/day')),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // The notes line up behind the names, or stand under them when
              // large text leaves no room.
              final fits =
                  nameWidth + noteWidth + timeWidth + 2 * (_gap + _side) + 9 <=
                  constraints.maxWidth;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (daysAway > 0 || (active != null && !hasBegun))
                    _Heading(
                      title: l10n.inDays(daysAway),
                      note: active == null || hasBegun
                          ? null
                          : athkar(active, color: theme.colorScheme.primary),
                    ),
                  for (final MapEntry(key: prayer, value: (:name, :time))
                      in times.entries) ...[
                    _Row(
                      name: name,
                      time: time,
                      at: day[prayer],
                      isNext: prayer == next.prayer,
                      nameWidth: fits ? nameWidth.ceilToDouble() : null,
                      note: (color, activeColor) => switch (prayer) {
                        Prayer.fajr when hasBegun => athkar(
                          AthkarPeriod.morning,
                          color: active == AthkarPeriod.morning
                              ? activeColor
                              : color,
                        ),
                        Prayer.asr when hasBegun => athkar(
                          AthkarPeriod.evening,
                          color: active == AthkarPeriod.evening
                              ? activeColor
                              : color,
                        ),
                        Prayer.maghrib when daysAway == 0 => FastingNote(
                          color: color,
                          activeColor: activeColor,
                        ),
                        _ => null,
                      },
                    ),
                    if (prayer == Prayer.maghrib && daysAway == 0)
                      const FastingQuestion(),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

TextStyle? _nameStyle(TextTheme text) => text.titleMedium;
TextStyle? _timeStyle(TextTheme text) => text.titleMedium?.copyWith(
  fontWeight: FontWeight.w600,
  fontFeatures: tabularFigures,
);

/// The day of the list if it is not today, and the athkar that are due now but
/// belong to the evening before.
class _Heading extends StatelessWidget {
  const new({required this.title, required this.note});

  final String title;
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: DayList._side),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        child: SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              ?note,
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends ConsumerWidget {
  const new({
    required this.name,
    required this.time,
    required this.at,
    required this.isNext,
    required this.nameWidth,
    required this.note,
  });

  final String name;
  final String time;
  final DateTime at;
  final bool isNext;

  /// Null where the note stands under the name.
  final double? nameWidth;

  /// Built with the colour of this row, and the one for what is due now.
  final Widget? Function(Color color, Color activeColor) note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasPassed = !ref.watch(nowProvider.select((now) => now.isBefore(at)));
    final color = isNext
        ? colors.onPrimaryContainer
        : hasPassed
        ? colors.onSurfaceVariant
        : colors.onSurface;
    final beside = note(
      isNext ? colors.onPrimaryContainer : colors.onSurfaceVariant,
      isNext ? colors.onPrimaryContainer : colors.primary,
    );
    // One thing to a screen reader, apart from the note.
    final nameText = Text(
      name,
      semanticsLabel: '$name, $time',
      style: _nameStyle(theme.textTheme)?.copyWith(color: color),
    );
    final timeText = ExcludeSemantics(
      child: Text(
        time,
        style: _timeStyle(theme.textTheme)?.copyWith(color: color),
      ),
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: DayList._side),
      decoration: BoxDecoration(
        color: isNext ? colors.primaryContainer : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: nameWidth != null
          ? Row(
              spacing: DayList._gap,
              children: [
                SizedBox(width: nameWidth, child: nameText),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: beside,
                  ),
                ),
                timeText,
              ],
            )
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // In line with the text of the note, a button.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      spacing: DayList._gap,
                      children: [
                        Expanded(child: nameText),
                        timeText,
                      ],
                    ),
                  ),
                  ?beside,
                ],
              ),
            ),
    );
  }
}
