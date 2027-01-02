import 'dart:async';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/core/wavy_progress.dart';
import 'package:ascend/features/notifications/presentation/reminder_subject.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:ascend/features/prayer_times/presentation/other_times.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:ascend/features/prayer_times/presentation/sky_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// What home counts down to. Once a prayer has begun, that is its iqama or the
/// sermon, where the user has set one. Then it is what comes first: the next
/// prayer, or one of the other times where home shows them.
typedef _Goal = ({
  PrayerInstant prayer,
  ExtraTime? other,
  DateTime? begins,
  DateTime at,
});

final _goalProvider = Provider.autoDispose<_Goal?>((ref) {
  final position = ref.watch(prayerPositionProvider);
  final schedule = ref.watch(prayerScheduleProvider);
  if (position == null || schedule == null) return null;
  final now = ref.watch(nowProvider);
  final (:current, :next) = position;
  final day = current == null ? null : schedule.day(current.day).valueOrNull;
  if (current != null && day != null && current.prayer.isObligatory) {
    final atMosque = ref.watch(
      settingsProvider.select(
        (s) => s.notifications.congregation(current.prayer, day, schedule),
      ),
    );
    if (atMosque != null && atMosque.isAfter(now)) {
      return (prayer: current, other: null, begins: current.at, at: atMosque);
    }
  }
  final around = ref.watch(otherTimesAroundProvider);
  final other = around.next;
  final last = around.last?.at;
  final prayed = current?.at;
  return (
    prayer: next,
    other:
        other?.time ??
        (next.prayer == Prayer.sunrise ? ExtraTime.sunrise : null),
    begins: last != null && (prayed == null || last.isAfter(prayed))
        ? last
        : prayed,
    at: other?.at ?? next.at,
  );
});

/// The first thing on home: the next prayer, how long until then, and the city
/// this is for. Between the adhan and the iqama it counts to the iqama.
class NextPrayerCard extends ConsumerWidget {
  const new({super.key});

  /// Where the sun goes, between the words and the land.
  static const _openSky = 20.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goal = ref.watch(_goalProvider);
    final schedule = ref.watch(prayerScheduleProvider);
    if (goal == null || schedule == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final text = Theme.of(context).textTheme;
    const ink = Sky.foreground;
    // The sky moves on once a minute.
    final minute = ref.watch(
      nowProvider.select(
        (now) => now.subtract(
          Duration(
            seconds: now.second,
            microseconds: now.microsecond + now.millisecond * 1000,
          ),
        ),
      ),
    );
    final (:prayer, :day, at: _) = goal.prayer;
    final now = ref.watch(nowProvider);
    final remaining = goal.at.difference(now);
    final other = goal.other;
    final name = other == null
        ? format.prayer(prayer, weekday: day.weekday)
        : format.extra(other);
    final time = format.time(goal.at, schedule.place.zoneId);
    final isJumuah = ref.watch(
      settingsProvider.select((s) => s.notifications.isJumuah(prayer, day)),
    );
    final isNext = other != null || goal.at == goal.prayer.at;
    final label = isNext
        ? l10n.iconPrayer
        : isJumuah
        ? l10n.untilSermon
        : l10n.untilIqama;
    final subject = other != null
        ? extraSubjectName(other)
        : isJumuah
        ? jumuahName
        : prayer.name;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: SkyView(schedule: schedule, at: minute, openSky: _openSky),
          ),
          // Ripples show over the sky.
          Material(
            type: MaterialType.transparency,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: Space.xl,
                    end: Space.sm,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: Space.sm,
                    children: [
                      Flexible(
                        flex: 4,
                        // Part of what is read out below.
                        child: ExcludeSemantics(
                          child: _Fitted(
                            Text(
                              other == null
                                  ? '$label · $time'
                                  : '${l10n.nextTime} · $time',
                              style: text.labelLarge?.copyWith(
                                color: ink,
                                fontFeatures: tabularFigures,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Flexible(
                        flex: 3,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            foregroundColor: ink,
                            padding: const EdgeInsets.symmetric(
                              horizontal: Space.md,
                            ),
                          ),
                          onPressed: () => unawaited(context.push('/location')),
                          icon: const Icon(Icons.place_outlined),
                          label: Text(
                            schedule.place.nameFor(context.languageCode),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  excludeSemantics: true,
                  onTap: () => unawaited(context.push('/prayer/$subject')),
                  label: isNext
                      ? format.digits(
                          l10n.nextPrayerSpoken(
                            name,
                            format.spokenDuration(remaining),
                            time,
                          ),
                        )
                      : [
                          name,
                          '$label: ${format.spokenDuration(remaining)}',
                          time,
                        ].join(', '),
                  child: InkWell(
                    onTap: () => unawaited(context.push('/prayer/$subject')),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.xl,
                        vertical: Space.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: Space.sm,
                        children: [
                          _NameAndTimeLeft(
                            name: Text(
                              name,
                              style: titleStyle(text.headlineLarge)
                                  ?.copyWith(color: ink),
                            ),
                            left: Text(
                              l10n.inTime(
                                format.shortDuration(remaining.startedMinutes),
                              ),
                              style: text.titleLarge?.copyWith(
                                color: ink,
                                fontWeight: FontWeight.w600,
                                fontFeatures: tabularFigures,
                              ),
                            ),
                          ),
                          WavyLine(
                            value: switch (goal.begins) {
                              final begins? =>
                                now.difference(begins).inSeconds /
                                    goal.at.difference(begins).inSeconds,
                              null => 0,
                            },
                            color: ink,
                            trackColor: ink.withValues(alpha: 0.28),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: _openSky),
                const ForbiddenTimesLine(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Side by side, or below each other with large text.
class _NameAndTimeLeft extends StatelessWidget {
  const new({required this.name, required this.left});

  final Text name;
  final Widget left;

  @override
  Widget build(BuildContext context) => context.hasLargeText
      ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [_Fitted(name), _Fitted(left)],
        )
      : LayoutBuilder(
          builder: (_, room) => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: Space.md,
            children: [
              // A long name has all the room that the time leaves. It gets
              // smaller, and the card does not.
              Expanded(
                child: Stack(
                  alignment: AlignmentDirectional.bottomStart,
                  children: [
                    Visibility.maintain(
                      visible: false,
                      child: Text(' ', style: name.style),
                    ),
                    _Fitted(name),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: room.maxWidth * 0.55),
                child: _Fitted(left),
              ),
            ],
          ),
        );
}

/// Long words get smaller rather than going on in a second line.
class _Fitted extends StatelessWidget {
  const new(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.bottomStart,
    child: child,
  );
}
