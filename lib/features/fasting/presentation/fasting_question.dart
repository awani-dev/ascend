import 'dart:async';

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

/// Asks once a day if the user wants that, with both answers one tap away. A
/// day of the plan needs no answer, but it can be changed here.
class FastingQuestion extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(fastingStatusProvider);
    final isAsked = switch (status) {
      FastingStatus.unanswered => true,
      FastingStatus.beforeFajr ||
      FastingStatus.fasting ||
      FastingStatus.notFasting => ref.watch(_changingAnswerProvider),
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
      padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 16, 8),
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
              _FastingAnswerButton(l10n.no, fasting: false),
              _FastingAnswerButton(l10n.yes, fasting: true),
            ],
          ),
        ],
      ),
    );
  }
}

/// Both look the same, so neither answer is pushed.
class _FastingAnswerButton extends ConsumerWidget {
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
      ref.read(_changingAnswerProvider.notifier).stop();
      unawaited(ref.read(fastingProvider.notifier).answer(fasting: fasting));
    },
    child: Text(label),
  );
}

/// The fast in a few words, with the date. A tap changes the answer. From
/// Fajr to Maghrib the [IftarRow] says more.
class FastingNote extends ConsumerWidget {
  const new({required this.color, required this.activeColor, super.key});

  final Color color;

  /// When the fast is done.
  final Color activeColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (ref.watch(_changingAnswerProvider)) return const SizedBox.shrink();
    switch (ref.watch(fastingStatusProvider)) {
      case FastingStatus.unanswered ||
          FastingStatus.fasting ||
          FastingStatus.hidden:
        return const SizedBox.shrink();
      case FastingStatus.forbidden:
        return Text(
          l10n.noFastingDay,
          style: theme.textTheme.labelLarge?.copyWith(color: color),
        );
      case FastingStatus.notFasting:
        return _ChangeButton(l10n.notFasting, color: color);
      case FastingStatus.beforeFajr:
        return _ChangeButton(l10n.fasting, color: color);
      case FastingStatus.completed:
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            Icon(Icons.check_circle_outlined, size: 20, color: activeColor),
            Flexible(
              child: Text(
                l10n.fastCompleted,
                style: theme.textTheme.labelLarge?.copyWith(color: activeColor),
              ),
            ),
          ],
        );
    }
  }
}

/// Only the countdown in the sky has seconds.
int _minutesUntil(WidgetRef ref, DateTime maghrib) => ref.watch(
  nowProvider.select((now) => maghrib.difference(now).startedMinutes),
);

/// The time left of the fast from Fajr on, as a line at the foot of the card
/// with the date. A tap changes the answer.
class IftarRow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maghrib = ref.watch(todayTimesProvider)?[Prayer.maghrib];
    final zone = ref.watch(prayerScheduleProvider)?.place.zoneId;
    if (ref.watch(fastingStatusProvider) != FastingStatus.fasting ||
        ref.watch(_changingAnswerProvider) ||
        maghrib == null ||
        zone == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimaryContainer;
    final minutes = _minutesUntil(ref, maghrib);
    return Semantics(
      button: true,
      hint: l10n.changeAnswer,
      child: Material(
        color: theme.colorScheme.primaryContainer,
        child: InkWell(
          onTap: ref.read(_changingAnswerProvider.notifier).start,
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
                  spacing: Space.lg,
                  children: [
                    // As wide as the moon above it.
                    SizedBox(
                      width: 28,
                      child: Icon(Icons.nightlight_outlined, color: ink),
                    ),
                    Expanded(
                      child: Text(
                        l10n.iftarIn(format.shortDuration(minutes)),
                        semanticsLabel: l10n.iftarIn(format.timeLeft(minutes)),
                      ),
                    ),
                    Text(format.time(maghrib, zone)),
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

class _ChangeButton extends ConsumerWidget {
  const new(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    hint: context.l10n.changeAnswer,
    child: TextButton.icon(
      icon: const Icon(Icons.edit_outlined, size: 16),
      iconAlignment: IconAlignment.end,
      style: TextButton.styleFrom(
        foregroundColor: color,
        iconColor: color,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsetsDirectional.only(end: 4),
      ),
      onPressed: ref.read(_changingAnswerProvider.notifier).start,
      label: Text(text),
    ),
  );
}
