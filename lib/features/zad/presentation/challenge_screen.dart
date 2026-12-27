import 'dart:async';

import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:ascend/features/zad/presentation/challenge_providers.dart';
import 'package:ascend/features/zad/presentation/challenge_texts.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/narration.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One challenge, with what it rests on. A shared link opens it.
class ChallengeScreen extends ConsumerStatefulWidget {
  const new({required this.name, super.key});

  /// Of a [Challenge], or of one that this version does not know.
  final String name;

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  static const _maxDays = 365;

  int? _days;
  bool _isStarting = false;

  Future<void> _start(Challenge challenge, ChallengeRun? running) async {
    if (_isStarting) return;
    final l10n = context.l10n;
    final controller = ref.read(challengeProvider.notifier);
    // There is one at a time, so the other one ends.
    if (running != null) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.challengeName(running.challenge)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.stopChallenge),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    setState(() => _isStarting = true);
    try {
      await controller.start(challenge, _days ?? challenge.days);
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  /// How far the challenge is, and the way to end it.
  List<Widget> _whileRunning(({int done, int total}) progress) {
    final l10n = context.l10n;
    return [
      Text(
        ref
            .formatter(context)
            .digits(l10n.challengeProgress(progress.done, progress.total)),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        style: OutlinedButton.styleFrom(minimumSize: ButtonSize.main),
        onPressed: () => unawaited(ref.read(challengeProvider.notifier).stop()),
        child: Text(l10n.stopChallenge),
      ),
    ];
  }

  /// How long it will take, why it cannot begin now, and the button.
  List<Widget> _beforeStart(Challenge challenge, ChallengeRun? running) {
    final l10n = context.l10n;
    final surahs = ref.watch(surahsProvider).value;
    final hifz = ref.watch(hifzProvider).value;
    final isOutOfSeason =
        challenge == Challenge.ramadan &&
        ref.watch(hijriTodayProvider)?.month != 9;
    final hasNothingLate =
        challenge.kind == ChallengeKind.firm &&
        surahs != null &&
        hifz != null &&
        ChallengeRun.needingReview(
          hifz,
          surahs,
          ref.watch(settingsProvider.select((s) => s.zad)).ladder,
          ref.watch(zadDayProvider),
        ).isEmpty;
    return [
      if (challenge.hasOwnLength) ...[
        StepperTile(
          label: l10n.challengeLength,
          value: _days ?? challenge.days!,
          text: ref
              .formatter(context)
              .digits(l10n.days(_days ?? challenge.days!)),
          min: 1,
          max: _maxDays,
          defaultValue: challenge.days,
          hint: l10n.challengeLengthHint,
          onChanged: (v) => setState(() => _days = v),
        ),
        const SizedBox(height: 16),
      ],
      if (isOutOfSeason) HintText(l10n.challengeRamadanLater),
      if (hasNothingLate) HintText(l10n.challengeNothingToReview),
      const SizedBox(height: 8),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
        onPressed: isOutOfSeason || hasNothingLate || _isStarting
            ? null
            : () => unawaited(_start(challenge, running)),
        child: Text(l10n.start),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final challenge = Challenge.values.asNameMap()[widget.name];
    if (challenge == null) {
      return ScrollPage(
        title: l10n.challenge,
        slivers: [
          pageList(
            padding: const EdgeInsets.all(16),
            children: [Text(l10n.unknownChallenge)],
          ),
        ],
      );
    }
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final loaded = ref.watch(challengeProvider);
    final running = loaded.value;
    final isRunning = running?.challenge == challenge;
    final narration = l10n.challengeNarration(challenge);
    final progress = isRunning
        ? ref.watch(challengeProgressProvider).value
        : null;
    // Read now, so that starting finds them.
    ref
      ..watch(surahsProvider)
      ..watch(hifzProvider);
    return ScrollPage(
      title: l10n.challengeName(challenge),
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Text(
              format.digits(l10n.challengeTask(challenge)),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            HintText(l10n.challengeBasis(challenge)),
            if (narration != null) ...[
              const SizedBox(height: 24),
              Narration(
                text: narration.text,
                source: narration.source,
                reference: narration.reference,
              ),
            ],
            const SizedBox(height: 24),
            if (progress != null)
              ..._whileRunning(progress)
            else if (!isRunning && loaded.hasValue)
              ..._beforeStart(challenge, running),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () => unawaited(
                shareText(
                  l10n.inviteMessage(
                    l10n.challengeName(challenge),
                    challenge.link,
                  ),
                ),
              ),
              icon: const Icon(Icons.share_outlined),
              label: Text(l10n.inviteToChallenge, textAlign: TextAlign.center),
            ),
            HintText(l10n.inviteHint),
          ],
        ),
      ],
    );
  }
}
