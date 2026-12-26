import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:ascend/features/zad/presentation/challenge_providers.dart';
import 'package:ascend/features/zad/presentation/challenge_texts.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The challenge on the Zad page, or the way to choose one.
class ChallengeCard extends ConsumerWidget {
  const new({super.key});

  Future<void> _choose(BuildContext context) async {
    final chosen = await showModalBottomSheet<Challenge>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const SafeArea(child: _Challenges()),
    );
    if (chosen != null && context.mounted) {
      unawaited(context.push('/zad/challenge/${chosen.name}'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final loaded = ref.watch(challengeProvider);
    if (!loaded.hasValue) return const SizedBox.shrink();
    final run = loaded.requireValue;
    if (run == null) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          title: Text(l10n.challenge),
          trailing: const Icon(Icons.add_outlined),
          onTap: () => unawaited(_choose(context)),
        ),
      );
    }
    final challenge = run.challenge;
    final progress = ref.watch(challengeProgressProvider).value;
    final isComplete =
        progress != null &&
        progress.total > 0 &&
        progress.done >= progress.total;
    final isOver = !isComplete && run.isOver(ref.watch(zadDayProvider));
    final controller = ref.read(challengeProvider.notifier);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            unawaited(context.push('/zad/challenge/${challenge.name}')),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                isComplete
                    ? l10n.challengeComplete(l10n.challengeName(challenge))
                    : l10n.challengeName(challenge),
                style: theme.textTheme.titleMedium,
              ),
              if (progress != null && !isComplete) ...[
                LinearProgressIndicator(
                  value: progress.total == 0
                      ? 0
                      : progress.done / progress.total,
                  minHeight: 8,
                  borderRadius: Corners.bar,
                ),
                Text(
                  format.digits(
                    l10n.challengeProgress(progress.done, progress.total),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (isOver) Text(l10n.challengeOver),
              if (isOver || isComplete)
                OverflowBar(
                  alignment: MainAxisAlignment.end,
                  spacing: 8,
                  children: [
                    if (isOver)
                      TextButton(
                        onPressed: () => unawaited(controller.carryOn()),
                        child: Text(l10n.carryOnButton),
                      ),
                    TextButton(
                      onPressed: () => unawaited(controller.stop()),
                      child: Text(l10n.finishHere),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Challenges extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isRamadan = ref.watch(hijriTodayProvider)?.isRamadan ?? false;
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.only(bottom: 12),
      children: [
        for (final challenge in Challenge.values)
          if (isRamadan || challenge != Challenge.ramadan)
            ListTile(
              title: Text(l10n.challengeName(challenge)),
              subtitle: Text(
                [
                  ref.formatter(context).digits(l10n.challengeTask(challenge)),
                  l10n.challengeBasis(challenge),
                ].join('\n'),
              ),
              isThreeLine: true,
              onTap: () => Navigator.of(context).pop(challenge),
            ),
      ],
    );
  }
}
