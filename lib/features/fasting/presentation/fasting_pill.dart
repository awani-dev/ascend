import 'dart:async';

import 'package:ascend/core/messages.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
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
/// and on a day of the plan, it counts down to iftar. After a no it is gone.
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
      FastingStatus.notFasting || FastingStatus.hidden => null,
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
      final changing = ref.read(_changingAnswerProvider.notifier)..stop();
      unawaited(ref.read(fastingProvider.notifier).answer(fasting: fasting));
      // The pill is gone after a no, so this is the way back.
      if (!fasting) {
        ScaffoldMessenger.of(context).say(
          context.l10n.notFasting,
          action: (label: context.l10n.undo, onTap: changing.start),
        );
      }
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
    // Only the countdown in the sky has seconds.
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

/// The fast in a few words.
class _Line extends ConsumerWidget {
  const new({
    required this.icon,
    required this.text,
    this.end,
    this.canChange = false,
  });

  final IconData icon;
  final Widget text;
  final String? end;

  /// Whether a tap changes the answer.
  final bool canChange;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    return Semantics(
      button: canChange,
      hint: canChange ? context.l10n.changeAnswer : null,
      child: Card(
        color: theme.colorScheme.primaryContainer,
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
