import 'dart:async';

import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/forbidden_times.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The first thing on home: the next prayer, how long until then, and the city
/// this is for.
class NextPrayerCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(prayerPositionProvider);
    final schedule = ref.watch(prayerScheduleProvider);
    if (position == null || schedule == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final ink = colors.onPrimary;
    final next = position.next;
    final remaining = next.at.difference(ref.watch(nowProvider));
    final name = format.prayer(next.prayer, weekday: next.day.weekday);
    final time = format.time(next.at, schedule.place.zoneId);
    final left = l10n.inTime(format.shortDuration(remaining.startedMinutes));

    return Card(
      color: colors.primary,
      clipBehavior: Clip.antiAlias,
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                    child: Text(
                      l10n.iconPrayer,
                      style: text.labelLarge?.copyWith(color: ink),
                    ),
                  ),
                  Flexible(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: ink),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              child: Semantics(
                container: true,
                excludeSemantics: true,
                label: format.digits(
                  l10n.nextPrayerSpoken(
                    name,
                    format.spokenDuration(remaining),
                    time,
                  ),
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
                        left,
                        style: text.titleLarge?.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w600,
                          fontFeatures: tabularFigures,
                        ),
                      ),
                    ),
                    LinearProgressIndicator(
                      value: _passed(position, remaining),
                      minHeight: 6,
                      color: ink,
                      backgroundColor: ink.withValues(alpha: 0.28),
                      borderRadius: Corners.bar,
                    ),
                  ],
                ),
              ),
            ),
            // One height, whichever of the two it is.
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: ref.watch(forbiddenNowProvider) != null
                  ? const ForbiddenTimeNotice()
                  : ExcludeSemantics(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        heightFactor: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.xl,
                          ),
                          child: Text(
                            l10n.beginsAt(time),
                            style: text.bodyMedium?.copyWith(color: ink),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// How much of the time between the last prayer and the next has passed.
double _passed(PrayerPosition position, Duration remaining) {
  final current = position.current;
  if (current == null) return 0;
  final whole = position.next.at.difference(current.at);
  return 1 - remaining.inSeconds / whole.inSeconds;
}

/// Side by side, or below each other with large text. Long words get smaller
/// rather than going on in a second line.
class _NameAndTimeLeft extends StatelessWidget {
  const new({required this.name, required this.left});

  final Widget name;
  final Widget left;

  @override
  Widget build(BuildContext context) {
    Widget fitted(Widget child) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: child,
    );
    return context.hasLargeText
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [fitted(name), fitted(left)],
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: Space.md,
            children: [
              Flexible(flex: 4, child: fitted(name)),
              Flexible(flex: 5, child: fitted(left)),
            ],
          );
  }
}
