import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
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

/// Whether the plan of the user has a fast on a day.
final plannedFastProvider = Provider.autoDispose.family<bool, CivilDate>(
  (ref, date) => ref
      .watch(settingsProvider.select((s) => s.fasting.plan))
      .includes(date, ref.watch(hijriOfDayProvider(date))),
);

/// The first fast of the plan from today on.
final nextFastProvider = Provider.autoDispose<CivilDate?>(
  (ref) => ref
      .watch(settingsProvider.select((s) => s.fasting.plan))
      .next(ref.watch(todayProvider), ref.watch(hijriLookupProvider)),
);

/// Finds the Hijri date of any day, for looking through many of them.
final hijriLookupProvider =
    Provider.autoDispose<HijriDate? Function(CivilDate)>((ref) {
      final adjustment = ref
          .watch(settingsProvider.select((s) => s.hijri))
          .dayAdjustment;
      final hijri = ref
          .watch(servicesProvider)
          .hijriFor(ref.read(settingsProvider));
      return (date) =>
          hijri.forDaytimeOf(date, adjustment: adjustment).valueOrNull;
    });

final fastingStatusProvider = Provider.autoDispose<FastingStatus>((ref) {
  final day = ref.watch(_todayTimesProvider);
  final answer = ref.watch(fastingProvider);
  // Nothing is shown until the stored answer is known, so it never flickers.
  if (day == null || answer.isLoading) return FastingStatus.hidden;
  final today = ref.watch(todayProvider);
  final status = FastingStatus.resolve(
    answer: answer.value,
    isPlanned: ref.watch(plannedFastProvider(today)),
    isForbidden: FastingPlan.isForbidden(ref.watch(hijriOfDayProvider(today))),
    today: today,
    now: ref.watch(nowProvider),
    maghrib: day[Prayer.maghrib],
  );
  final asks = ref.watch(settingsProvider.select((s) => s.fasting.askOnHome));
  return status == FastingStatus.unanswered && !asks
      ? FastingStatus.hidden
      : status;
});

/// Asks once a day if the user wants that, with both answers one tap away. A
/// day of the plan needs no answer, but it can be changed here.
class FastingQuestion extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(fastingStatusProvider);
    final isAsked = switch (status) {
      FastingStatus.unanswered => true,
      FastingStatus.fasting ||
      FastingStatus.notFasting => ref.watch(_changingProvider),
      FastingStatus.completed ||
      FastingStatus.forbidden ||
      FastingStatus.hidden => false,
    };
    return FadeSwitcher(
      child: isAsked
          ? const _Question()
          : const SizedBox(width: double.infinity),
    );
  }
}

class _Question extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 8, 4),
      child: OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        overflowAlignment: OverflowBarAlignment.end,
        spacing: 8,
        overflowSpacing: 8,
        children: [
          Text(
            l10n.fastingToday,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              _Answer(l10n.no, fasting: false),
              _Answer(l10n.yes, fasting: true),
            ],
          ),
        ],
      ),
    );
  }
}

/// Both look the same, so neither answer is pushed.
class _Answer extends ConsumerWidget {
  const new(this.label, {required this.fasting});

  final String label;
  final bool fasting;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.tonal(
    style: FilledButton.styleFrom(
      minimumSize: const Size(56, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
    onPressed: () {
      unawaited(HapticFeedback.selectionClick());
      ref.read(_changingProvider.notifier).stop();
      unawaited(ref.read(fastingProvider.notifier).answer(fasting: fasting));
    },
    child: Text(label),
  );
}

/// The fast in a few words, for the row of Maghrib: the time left until then,
/// or that it is done. A tap changes the answer.
class FastingNote extends ConsumerWidget {
  const new({required this.color, required this.activeColor, super.key});

  final Color color;

  /// While fasting, and when the fast is done.
  final Color activeColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (ref.watch(_changingProvider)) return const SizedBox.shrink();
    switch (ref.watch(fastingStatusProvider)) {
      case FastingStatus.unanswered || FastingStatus.hidden:
        return const SizedBox.shrink();
      case FastingStatus.forbidden:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Text(
            l10n.noFastingDay,
            style: theme.textTheme.labelLarge?.copyWith(color: color),
          ),
        );
      case FastingStatus.notFasting:
        return _ChangeButton(l10n.notFasting, color: color);
      case FastingStatus.completed:
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(Icons.check_circle_outlined, size: 20, color: activeColor),
              Flexible(
                child: Text(
                  l10n.fastCompleted,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: activeColor,
                  ),
                ),
              ),
            ],
          ),
        );
      case FastingStatus.fasting:
        final maghrib = ref.watch(_todayTimesProvider)?[Prayer.maghrib];
        if (maghrib == null) return const SizedBox.shrink();
        final format = ref.formatter(context);
        // Started minutes count, so it never says 0 before Maghrib. Only the
        // countdown in the sky has seconds.
        final minutes = ref.watch(
          nowProvider.select(
            (now) => (maghrib.difference(now).inSeconds / 60).ceil(),
          ),
        );
        return _ChangeButton(
          l10n.iftarIn(format.shortDuration(minutes)),
          color: activeColor,
          spoken: l10n.iftarIn(format.timeLeft(minutes)),
        );
    }
  }
}

class _ChangeButton extends ConsumerWidget {
  const new(this.text, {required this.color, this.spoken});

  final String text;
  final Color color;

  /// For screen readers, when [text] is shortened.
  final String? spoken;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    hint: context.l10n.changeAnswer,
    child: TextButton(
      style: TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      onPressed: ref.read(_changingProvider.notifier).start,
      child: Text(text, semanticsLabel: spoken),
    ),
  );
}
