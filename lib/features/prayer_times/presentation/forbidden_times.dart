import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The forbidden time that is passing now, if any, and when voluntary prayers
/// are allowed again.
final forbiddenNowProvider =
    Provider.autoDispose<({ForbiddenWindow window, DateTime until})?>((ref) {
      final day = ref
          .watch(prayerScheduleProvider)
          ?.day(ref.watch(todayProvider))
          .valueOrNull;
      final now = ref.watch(nowProvider);
      final window = day?.forbiddenAt(now);
      return window == null
          ? null
          : (window: window, until: day!.forbiddenUntil(now)!);
    });

/// When the next forbidden time begins. Null where the sun does not allow to
/// tell.
final nextForbiddenProvider = Provider.autoDispose<DateTime?>((ref) {
  final now = ref.watch(nowProvider);
  return ref
      .watch(prayerScheduleProvider)
      ?.days(ref.watch(todayProvider), 2)
      .expand((day) => day.forbidden)
      .where((window) => window.start.isAfter(now))
      .firstOrNull
      ?.start;
});

/// Whether voluntary prayers are allowed now, and until when. A tap explains
/// the forbidden times. The last line of the next prayer's card, and the only
/// place on home that speaks of them.
class ForbiddenTimesLine extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(forbiddenNowProvider);
    final schedule = ref.watch(prayerScheduleProvider);
    if (schedule == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    const ink = Sky.foreground;
    String time(DateTime at) => format.time(at, schedule.place.zoneId);
    final next = ref.watch(nextForbiddenProvider);
    final after = now?.window.time.after;
    return InkWell(
      onTap: () => unawaited(context.push('/forbidden-times')),
      child: Container(
        constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
        padding: const EdgeInsetsDirectional.only(
          start: Space.xl,
          end: Space.md,
        ),
        child: Row(
          spacing: Space.sm,
          children: [
            Icon(
              now == null ? Icons.check_circle_outlined : Icons.block_outlined,
              size: 20,
              color: ink,
            ),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  now == null
                      ? next == null
                            ? l10n.forbiddenTimes
                            : l10n.voluntaryUntil(time(next))
                      : after == null
                      ? l10n.noVoluntaryUntil(time(now.until))
                      : l10n.noVoluntaryAfter(
                          format.prayer(after),
                          time(now.until),
                        ),
                  semanticsLabel: now == null || after == null
                      ? null
                      : [
                          if (after == Prayer.fajr)
                            l10n.afterFajrPrayer
                          else
                            l10n.afterAsrPrayer,
                          l10n.noVoluntaryUntil(time(now.until)),
                        ].join(', '),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: ink),
                ),
              ),
            ),
            const Icon(Icons.chevron_right_outlined, color: ink),
          ],
        ),
      ),
    );
  }
}
