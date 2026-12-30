import 'dart:async';

import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/page_layout.dart';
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
class FastingCard extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isChanging = ref.watch(_changingAnswerProvider);
    final change = ref.read(_changingAnswerProvider.notifier).start;
    final content = switch (ref.watch(fastingStatusProvider)) {
      FastingStatus.unanswered => const _Question(),
      FastingStatus.beforeFajr ||
      FastingStatus.fasting ||
      FastingStatus.notFasting when isChanging => const _Question(),
      FastingStatus.fasting => _Iftar(onTap: change),
      FastingStatus.beforeFajr => HomeRow(
        icon: const Icon(Icons.nightlight_outlined),
        title: Text(l10n.fasting),
        tooltip: l10n.changeAnswer,
        isNow: true,
        onTap: change,
      ),
      FastingStatus.completed => HomeRow(
        icon: const Icon(Icons.check_circle_outlined),
        title: Text(l10n.fastCompleted),
        isNow: true,
        onTap: null,
      ),
      FastingStatus.forbidden => HomeRow(
        icon: const Icon(Icons.info_outlined),
        title: Text(l10n.noFastingDay),
        onTap: null,
      ),
      FastingStatus.notFasting => _DayEnd(onTap: change),
      FastingStatus.dayOver => const _NightEnd(),
      FastingStatus.hidden => const SizedBox.shrink(),
    };
    return FadeSwitcher(
      child: KeyedSubtree(key: ValueKey(content.runtimeType), child: content),
    );
  }
}

class _Question extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final answers = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: Space.sm,
      children: [
        _AnswerButton(l10n.no, fasting: false),
        _AnswerButton(l10n.yes, fasting: true),
      ],
    );
    // Beside large words there is no room for them.
    final isBelow = context.hasLargeText;
    return HomeRow(
      icon: const Icon(Icons.nightlight_outlined),
      title: isBelow
          ? Text(l10n.fastingToday)
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(l10n.fastingToday, maxLines: 1, softWrap: false),
            ),
      detail: isBelow ? answers : null,
      trailing: isBelow ? null : answers,
      onTap: null,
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
class _Iftar extends ConsumerWidget {
  const new({required this.onTap});
  final VoidCallback onTap;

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
    return HomeRow(
      icon: const Icon(Icons.nightlight_outlined),
      title: Text(l10n.fasting),
      detail: Text(
        l10n.iftarIn(format.shortDuration(minutes)),
        semanticsLabel: l10n.iftarIn(format.timeLeft(minutes)),
      ),
      trailing: Text(format.time(maghrib, zone)),
      tooltip: l10n.changeAnswer,
      isNow: true,
      onTap: onTap,
    );
  }
}

/// The time left of a day without a fast.
class _DayEnd extends ConsumerWidget {
  const new({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maghrib = ref.watch(todayTimesProvider)?[Prayer.maghrib];
    if (maghrib == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return HomeRow(
      icon: const Icon(Icons.light_mode_outlined),
      title: Text(l10n.notFasting),
      detail: _TimeLeft(l10n.dayEndsIn, until: maghrib),
      tooltip: l10n.changeAnswer,
      onTap: onTap,
    );
  }
}

/// The time left of the night after it, which ends at the next Fajr.
class _NightEnd extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tomorrow = ref.watch(todayProvider).addDays(1);
    final fajr = ref
        .watch(prayerScheduleProvider)
        ?.day(tomorrow)
        .valueOrNull?[Prayer.fajr];
    if (fajr == null) return const SizedBox.shrink();
    return HomeRow(
      icon: const Icon(Icons.dark_mode_outlined),
      title: _TimeLeft(context.l10n.nightEndsIn, until: fajr),
      onTap: null,
    );
  }
}

/// Counts down with seconds.
class _TimeLeft extends ConsumerWidget {
  const new(this.words, {required this.until});

  final String Function(String time) words;
  final DateTime until;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final left = until.difference(ref.watch(nowProvider));
    return Text(
      words(format.shortCountdown(left)),
      semanticsLabel: words(format.timeLeft(left.startedMinutes)),
      style: const TextStyle(fontFeatures: tabularFigures),
    );
  }
}
