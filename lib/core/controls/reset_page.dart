import 'dart:async';

import 'package:ascend/core/messages.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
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
      onPressed: () {
        final before = ref.read(settingsProvider);
        // The undo outlives the page.
        final settings = ref.read(settingsProvider.notifier);
        void take(AppSettings other) =>
            unawaited(settings.change((s) => takeFrom(s, other)));
        take(const AppSettings());
        ScaffoldMessenger.of(context).say(
          context.l10n.pageReset,
          action: (label: context.l10n.undo, onTap: () => take(before)),
        );
      },
      icon: const Icon(Icons.restart_alt_outlined),
      label: Text(context.l10n.resetPage),
    ),
  );
}
