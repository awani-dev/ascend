import 'dart:async';

import 'package:ascend/core/messages.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Puts a page of settings back to its defaults, with an undo.
class ResetPage extends ConsumerWidget {
  const new(this.takeFrom, {super.key});

  /// The settings `s` with everything that is on the page taken from `other`.
  final AppSettings Function(AppSettings s, AppSettings other) takeFrom;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      style: TextButton.styleFrom(padding: EdgeInsets.zero),
      onPressed: () async {
        final before = ref.read(settingsProvider);
        // The undo outlives the page.
        final settings = ref.read(settingsProvider.notifier);
        final messenger = ScaffoldMessenger.of(context);
        final AppLocalizations(:pageReset, :undo) = context.l10n;
        Future<void> take(AppSettings other) =>
            settings.change((s) => takeFrom(s, other));
        await take(const AppSettings());
        messenger.say(
          pageReset,
          action: (label: undo, onTap: () => unawaited(take(before))),
        );
      },
      icon: const Icon(Icons.restart_alt_outlined),
      label: Text(context.l10n.resetPage),
    ),
  );
}
