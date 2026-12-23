import 'dart:async';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:ascend/features/prayer_times/presentation/moment_icon.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

final fastingProvider =
    AsyncNotifierProvider<FastingController, FastingAnswer?>(
      FastingController.new,
    );

final class FastingController extends AsyncNotifier<FastingAnswer?> {
  @override
  Future<FastingAnswer?> build() =>
      ref.watch(servicesProvider).fasting.latest();

  Future<void> answer({required bool fasting}) async {
    final answer = (day: ref.read(todayProvider), fasting: fasting);
    state = AsyncData(answer);
    await ref.read(servicesProvider).fasting.save(answer);
    // Iftar reminders depend on the answer.
    ref.read(replanProvider.notifier).request();
  }
}

/// Whether the user is changing an answer they already gave.
final _changingProvider = NotifierProvider.autoDispose<_Changing, bool>(
  _Changing.new,
);

final class _Changing extends Notifier<bool> {
  @override
  bool build() => false;

  void start() => state = true;
  void stop() => state = false;
}

/// Today's times, or null where they cannot be calculated.
final _todayTimesProvider = Provider.autoDispose<PrayerDay?>((ref) {
  final today = ref.watch(todayProvider);
  return ref.watch(scheduleProvider)?.day(today).valueOrNull;
});

final fastingStatusProvider = Provider.autoDispose<FastingStatus>((ref) {
  if (!ref.watch(settingsProvider.select((s) => s.fasting.askOnHome))) {
    return FastingStatus.hidden;
  }
  final day = ref.watch(_todayTimesProvider);
  final answer = ref.watch(fastingProvider);
  // Nothing is shown until the stored answer is known, so it never flickers.
  if (day == null || answer.isLoading) return FastingStatus.hidden;
  return FastingStatus.resolve(
    answer: answer.value,
    today: ref.watch(todayProvider),
    now: ref.watch(nowProvider),
    maghrib: day[Prayer.maghrib],
  );
});

/// The fast, under the sky: first the question, then the time left until
/// Maghrib over a line that fills from Fajr on. On other days it takes no
/// room.
class FastingPill extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(fastingStatusProvider);
    final changing = ref.watch(_changingProvider);
    final content = switch (status) {
      FastingStatus.hidden => null,
      FastingStatus.completed => const _Completed(),
      FastingStatus.unanswered => const _Question(),
      _ when changing => const _Question(),
      FastingStatus.notFasting => null,
      FastingStatus.fasting => const _InProgress(),
    };
    return FadeSwitcher(
      child: content == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              key: ValueKey(content.runtimeType),
              padding: const EdgeInsets.only(bottom: 12),
              child: content,
            ),
    );
  }
}

/// A quiet way back to the question after answering no.
class NotFastingChip extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown =
        ref.watch(fastingStatusProvider) == FastingStatus.notFasting &&
        !ref.watch(_changingProvider);
    if (!shown) return const SizedBox.shrink();
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
        padding: const EdgeInsetsDirectional.only(start: 8),
      ),
      onPressed: ref.read(_changingProvider.notifier).start,
      icon: const Icon(Icons.dark_mode_outlined, size: 18),
      label: Text(context.l10n.notFasting),
    );
  }
}

/// The card the fast is shown in, like the others on home.
class _Shell extends StatelessWidget {
  const new({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

/// A title with a line under it. [end] stands at the far side, or on its own
/// line when text is large.
class _Heading extends StatelessWidget {
  const new({
    required this.moment,
    required this.title,
    required this.detail,
    this.end,
  });

  final DayMoment moment;
  final String title;
  final String detail;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      overflowAlignment: OverflowBarAlignment.end,
      spacing: 8,
      overflowSpacing: 8,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBadge.art(moment.icon),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(
                    detail,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        ?end,
      ],
    );
  }
}

/// The fast from Fajr to Maghrib as a line, with a dot where the day is now.
class _FastLine extends ConsumerWidget {
  const new({required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final width = 8 * ref.progressThickness;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: Motion.of(context, Motion.long),
      curve: Motion.curve,
      builder: (context, value, _) => CustomPaint(
        size: Size(double.infinity, width + 8),
        painter: _LinePainter(
          progress: value,
          width: width,
          track: colors.surfaceContainerHighest,
          color: colors.primary,
          center: colors.surface,
          isRtl: Directionality.of(context) == TextDirection.rtl,
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  const new({
    required this.progress,
    required this.width,
    required this.track,
    required this.color,
    required this.center,
    required this.isRtl,
  });

  final double progress;
  final double width;
  final Color track;
  final Color color;
  final Color center;
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    // Room for the dot at both ends.
    final edge = size.height / 2;
    final y = size.height / 2;
    final now = Offset(edge + (size.width - edge * 2) * progress, y);
    final line = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    canvas
      ..drawLine(
        Offset(edge, y),
        Offset(size.width - edge, y),
        line..color = track,
      )
      ..drawLine(Offset(edge, y), now, line..color = color)
      ..drawCircle(now, edge, Paint()..color = color)
      ..drawCircle(now, edge * 0.45, Paint()..color = center);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.progress != progress ||
      old.width != width ||
      old.track != track ||
      old.color != color ||
      old.center != center ||
      old.isRtl != isRtl;
}

class _Question extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    void answer({required bool fasting}) {
      unawaited(HapticFeedback.selectionClick());
      ref.read(_changingProvider.notifier).stop();
      unawaited(ref.read(fastingProvider.notifier).answer(fasting: fasting));
    }

    // The same size, so neither answer is pushed.
    const size = Size(56, 48);
    const padding = EdgeInsets.symmetric(horizontal: 12);
    return _Shell(
      child: _Heading(
        moment: DayMoment.fajr,
        title: l10n.fastingToday,
        detail: ref.maghribLabel(context),
        end: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: size,
                padding: padding,
              ),
              onPressed: () => answer(fasting: false),
              child: Text(l10n.no),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: size,
                padding: padding,
              ),
              onPressed: () => answer(fasting: true),
              child: Text(l10n.yes),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the fast is doing, on one line with the time of Maghrib.
class _Line extends StatelessWidget {
  const new({required this.icon, required this.title, required this.end});

  final Widget icon;
  final String title;
  final String end;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      spacing: 10,
      children: [
        IconTheme.merge(
          data: IconThemeData(size: 22, color: theme.colorScheme.primary),
          child: icon,
        ),
        // The time goes below when large text leaves no room beside it.
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              Text(
                end,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: tabularFigures,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

extension on WidgetRef {
  String maghribTime(BuildContext context) {
    final day = watch(_todayTimesProvider);
    final schedule = watch(scheduleProvider);
    if (day == null || schedule == null) return '';
    return formatter(context).time(day[Prayer.maghrib], schedule.place.zoneId);
  }

  /// Such as "Maghrib · 18:50".
  String maghribLabel(BuildContext context) {
    const prayer = Prayer.maghrib;
    final format = formatter(context);
    return '${format.prayer(prayer)} \u00B7 ${maghribTime(context)}';
  }
}

class _InProgress extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final day = ref.watch(_todayTimesProvider);
    if (day == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final now = ref.watch(nowProvider);
    final (fajr, maghrib) = (day[Prayer.fajr], day[Prayer.maghrib]);
    final remaining = maghrib.difference(now);
    // Started minutes count, so it never says 0 before Maghrib.
    final minutes = (remaining.inSeconds / 60).ceil();
    // Whole minutes, so the line does not animate every second.
    final progress =
        now.difference(fajr).inMinutes / maghrib.difference(fajr).inMinutes;

    return _Shell(
      onTap: ref.read(_changingProvider.notifier).start,
      child: Semantics(
        excludeSemantics: true,
        label: l10n.fastingCountdown(
          format.digits(format.spokenDuration(remaining)),
        ),
        hint: l10n.changeAnswer,
        child: Column(
          spacing: 10,
          children: [
            _Line(
              icon: DayMoment.maghrib.icon,
              // To the minute. Only the countdown in the sky has seconds.
              title: l10n.iftarIn(format.timeLeft(minutes)),
              end: ref.maghribTime(context),
            ),
            _FastLine(progress: progress.clamp(0.0, 1.0)),
          ],
        ),
      ),
    );
  }
}

class _Completed extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Shell(
    child: Column(
      spacing: 10,
      children: [
        _Line(
          icon: const Icon(Icons.check_circle_outlined),
          title: context.l10n.fastCompleted,
          end: ref.maghribTime(context),
        ),
        const _FastLine(progress: 1),
      ],
    ),
  );
}
