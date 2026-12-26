import 'dart:async';

import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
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
      ref.read(_changingAnswerProvider.notifier).stop();
      unawaited(ref.read(fastingProvider.notifier).answer(fasting: fasting));
    },
    child: Text(label),
  );
}

/// The fast in a few words, beside the date: from Fajr on the time left until
/// Maghrib, then that it is done. A tap changes the answer.
class FastingNote extends ConsumerWidget {
  const new({
    required this.color,
    required this.activeColor,
    this.hasCard = false,
    super.key,
  });

  final Color color;

  /// Whether an [IftarCard] has the time left.
  final bool hasCard;

  /// While fasting, and when the fast is done.
  final Color activeColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (ref.watch(_changingAnswerProvider)) return const SizedBox.shrink();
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
        return _ChangeButton(l10n.notFasting, color: color, hasSign: true);
      case FastingStatus.beforeFajr:
        return _ChangeButton(l10n.fasting, color: color, hasSign: true);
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
        final maghrib = ref.watch(todayTimesProvider)?[Prayer.maghrib];
        if (maghrib == null || hasCard) return const SizedBox.shrink();
        final format = ref.formatter(context);
        final minutes = _minutesUntil(ref, maghrib);
        return _ChangeButton(
          l10n.iftarIn(format.shortDuration(minutes)),
          color: activeColor,
          spoken: l10n.iftarIn(format.timeLeft(minutes)),
        );
    }
  }
}

/// Started minutes count, so it never says 0 before Maghrib. Only the countdown
/// in the sky has seconds.
int _minutesUntil(WidgetRef ref, DateTime maghrib) => ref.watch(
  nowProvider.select((now) => (maghrib.difference(now).inSeconds / 60).ceil()),
);

/// The time left of the fast from Fajr on, as the one thing that matters now. A
/// tap changes the answer.
class IftarCard extends ConsumerWidget {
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
    final minutes = _minutesUntil(ref, maghrib);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: NowCard(
        icon: const Icon(Icons.nightlight_outlined),
        title: l10n.iftarIn(format.shortDuration(minutes)),
        titleSpoken: l10n.iftarIn(format.timeLeft(minutes)),
        detail: l10n.fasting,
        trailing: Text(format.time(maghrib, zone)),
        hint: l10n.changeAnswer,
        onTap: ref.read(_changingAnswerProvider.notifier).start,
      ),
    );
  }
}

class _ChangeButton extends ConsumerWidget {
  const new(
    this.text, {
    required this.color,
    this.spoken,
    this.hasSign = false,
  });

  final String text;
  final Color color;

  /// For screen readers, when [text] is shortened.
  final String? spoken;

  /// Whether to show that it can be changed, for a text that looks like the
  /// plain words beside other times.
  final bool hasSign;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    hint: context.l10n.changeAnswer,
    child: TextButton.icon(
      icon: hasSign ? const Icon(Icons.edit_outlined, size: 16) : null,
      iconAlignment: IconAlignment.end,
      style: TextButton.styleFrom(
        foregroundColor: color,
        iconColor: color,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      onPressed: ref.read(_changingAnswerProvider.notifier).start,
      label: Text(text, semanticsLabel: spoken),
    ),
  );
}
