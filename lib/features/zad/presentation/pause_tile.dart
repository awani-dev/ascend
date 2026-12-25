import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/zad/presentation/narration.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Stops everything that is expected, for as long as the user likes. It never
/// asks why.
class PauseTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(pauseProvider) != null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: PausedNotice(),
      );
    }
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(context.l10n.pause),
      subtitle: Text(context.l10n.pauseHint),
      trailing: const Icon(Icons.pause_outlined),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: _PauseSheet(),
          ),
        ),
      ),
    );
  }
}

class _PauseSheet extends ConsumerWidget {
  const new();

  Future<void> _untilDate(BuildContext context, WidgetRef ref) async {
    final today = ref.read(zadDayProvider);
    DateTime local(CivilDate date) => DateTime(date.year, date.month, date.day);
    final navigator = Navigator.of(context);
    final days = ref.read(zadDaysProvider.notifier);
    final picked = await showDatePicker(
      context: context,
      initialDate: local(today),
      firstDate: local(today),
      lastDate: local(today.addDays(365)),
    );
    if (picked == null) return;
    await days.pause(last: CivilDate(picked.year, picked.month, picked.day));
    if (navigator.mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final style = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.pause, style: context.titleFont(theme.textTheme.titleLarge)),
        const SizedBox(height: 4),
        Text(l10n.pauseHint, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 20),
        FilledButton.tonal(
          style: style,
          onPressed: () {
            unawaited(ref.read(zadDaysProvider.notifier).pause());
            Navigator.of(context).pop();
          },
          child: Text(l10n.pauseOpen),
        ),
        const SizedBox(height: 8),
        FilledButton.tonal(
          style: style,
          onPressed: () => unawaited(_untilDate(context, ref)),
          child: Text(l10n.pauseUntilDate),
        ),
        const SizedBox(height: 28),
        Narration(text: l10n.hadithAway, source: l10n.hadithAwaySource),
      ],
    );
  }
}

/// [PausedNotice] in the place of what would be due.
class PausedCard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const Card(
    child: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(20, 16, 12, 8),
      child: PausedNotice(),
    ),
  );
}

/// Says that nothing is expected now, and until when. The button goes on.
class PausedNotice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final format = ref.formatter(context);
    final last = ref.watch(pauseProvider)?.last;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.paused, style: theme.textTheme.titleMedium),
        if (last != null)
          Text(
            '${l10n.pauseUntilDate} · ${format.shortDate(last)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () =>
                unawaited(ref.read(zadDaysProvider.notifier).resume()),
            child: Text(l10n.continueLabel),
          ),
        ),
      ],
    );
  }
}
