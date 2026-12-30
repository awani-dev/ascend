import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the user is changing an answer they already gave.
final _changingAnswerProvider =
    NotifierProvider.autoDispose<_ChangingAnswer, bool>(_ChangingAnswer.new);

final class _ChangingAnswer extends Notifier<bool> {
  @override
  bool build() => false;

  void start() => state = true;
  void stop() => state = false;
}

/// The fast of today. It asks once a day if the user wants that. After a yes,
/// and on a day of the plan, it counts down to iftar, and after a no to the end
/// of the day. From Maghrib on, without a fast, it counts down to Fajr.
class FastingPill extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isChanging = ref.watch(_changingAnswerProvider);
    final content = switch (ref.watch(fastingStatusProvider)) {
      FastingStatus.unanswered => const _Question(),
      FastingStatus.beforeFajr ||
      FastingStatus.fasting ||
      FastingStatus.notFasting when isChanging => const _Question(),
      FastingStatus.fasting => const _Countdown(),
      FastingStatus.beforeFajr => _Line(
        icon: Icons.nightlight_outlined,
        text: Text(context.l10n.fasting),
        canChange: true,
      ),
      FastingStatus.completed => _Line(
        icon: Icons.check_circle_outlined,
        text: Text(context.l10n.fastCompleted),
      ),
      FastingStatus.forbidden => _Line(
        icon: Icons.info_outlined,
        text: Text(context.l10n.noFastingDay),
      ),
      FastingStatus.notFasting => const _DayPart(isDay: true),
      FastingStatus.dayOver => const _DayPart(isDay: false),
      FastingStatus.hidden => null,
    };
    return FadeSwitcher(
      child: content == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              key: ValueKey(content.runtimeType),
              padding: const EdgeInsets.only(bottom: Space.sm),
              child: content,
            ),
    );
  }
}

class _Question extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Card(
      shape: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: Space.xl, end: 4),
        child: OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          overflowAlignment: OverflowBarAlignment.end,
          spacing: Space.sm,
          children: [
            Text(
              l10n.fastingToday,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.sm,
              children: [
                _AnswerButton(l10n.no, fasting: false),
                _AnswerButton(l10n.yes, fasting: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Both look the same, so neither answer is pushed.
class _AnswerButton extends ConsumerWidget {
  const new(this.label, {required this.fasting});

  final String label;
  final bool fasting;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.tonal(
    // Low, but as easy to hit as every button.
    style: FilledButton.styleFrom(
      minimumSize: const Size(56, 40),
      tapTargetSize: MaterialTapTargetSize.padded,
      padding: const EdgeInsets.symmetric(horizontal: 12),
    ),
    onPressed: () {
      unawaited(HapticFeedback.selectionClick());
      ref.read(_changingAnswerProvider.notifier).stop();
      unawaited(ref.read(fastingProvider.notifier).answer(fasting: fasting));
    },
    child: Text(label),
  );
}

/// The time left of the fast, from Fajr on.
class _Countdown extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maghrib = ref.watch(todayTimesProvider)?[Prayer.maghrib];
    final zone = ref.watch(prayerScheduleProvider)?.place.zoneId;
    if (maghrib == null || zone == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final minutes = ref.watch(
      nowProvider.select((now) => maghrib.difference(now).startedMinutes),
    );
    return _Line(
      icon: Icons.nightlight_outlined,
      text: Text(
        l10n.iftarIn(format.shortDuration(minutes)),
        semanticsLabel: l10n.iftarIn(format.timeLeft(minutes)),
      ),
      end: format.time(maghrib, zone),
      canChange: true,
    );
  }
}

/// The time left of a day without a fast, or of the night after it.
class _DayPart extends ConsumerWidget {
  const new({required this.isDay});

  /// From midnight to Maghrib. The night ends at the next Fajr.
  final bool isDay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(todayProvider);
    final times = ref
        .watch(prayerScheduleProvider)
        ?.day(isDay ? today : today.addDays(1))
        .valueOrNull;
    if (times == null) return const SizedBox.shrink();
    final end = times[isDay ? Prayer.maghrib : Prayer.fajr];
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final endsIn = isDay ? l10n.dayEndsIn : l10n.nightEndsIn;
    final left = end.difference(ref.watch(nowProvider));
    return _Line(
      icon: isDay ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      text: Text(
        endsIn(format.shortCountdown(left)),
        semanticsLabel: endsIn(format.timeLeft(left.startedMinutes)),
        style: const TextStyle(fontFeatures: tabularFigures),
      ),
      isQuiet: true,
      canChange: isDay,
    );
  }
}

/// The fast in a few words.
class _Line extends ConsumerWidget {
  const new({
    required this.icon,
    required this.text,
    this.end,
    this.isQuiet = false,
    this.canChange = false,
  });

  final IconData icon;
  final Widget text;
  final String? end;

  /// Without the color that marks a fast.
  final bool isQuiet;

  /// Whether a tap changes the answer.
  final bool canChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ink = isQuiet
        ? theme.colorScheme.onSurface
        : theme.colorScheme.onPrimaryContainer;
    return Semantics(
      button: canChange,
      hint: canChange ? context.l10n.changeAnswer : null,
      child: Card(
        color: isQuiet ? null : theme.colorScheme.primaryContainer,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: canChange
              ? ref.read(_changingAnswerProvider.notifier).start
              : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.xl,
                vertical: Space.xs,
              ),
              child: DefaultTextStyle.merge(
                style: theme.textTheme.titleSmall?.copyWith(color: ink),
                child: Row(
                  spacing: Space.md,
                  children: [
                    Icon(icon, color: ink),
                    Expanded(child: text),
                    if (end case final end?) Text(end),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
