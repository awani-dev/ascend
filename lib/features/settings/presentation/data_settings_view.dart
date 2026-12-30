import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/confirm.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/settings/presentation/backup_controller.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DataSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final replacedAt = ref.watch(replacedAtProvider).value;
    return SettingsColumn(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const IconBadge(Icons.upload_file_outlined, hue: Hue.blue),
          title: Text(l10n.exportSettings),
          subtitle: Text('${l10n.exportHint}\n${l10n.backupPrivate}'),
          onTap: () => unawaited(_export(context, ref)),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const IconBadge(Icons.download_outlined, hue: Hue.green),
          title: Text(l10n.importSettings),
          subtitle: Text(l10n.importHint),
          onTap: () => unawaited(_restore(context, ref)),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const IconBadge(Icons.restart_alt_outlined, hue: Hue.orange),
          title: Text(l10n.resetSettings),
          subtitle: Text(l10n.resetHint),
          onTap: () => unawaited(_reset(context, ref)),
        ),
        if (replacedAt != null)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const IconBadge(Icons.undo_outlined, hue: Hue.violet),
            title: Text(l10n.undoReplace),
            subtitle: Text(l10n.backFrom(_date(context, ref, replacedAt))),
            onTap: () async {
              final confirmed = await confirm(
                context,
                title: l10n.undoReplace,
                action: l10n.undo,
                text: l10n.backFrom(_date(context, ref, replacedAt)),
              );
              if (confirmed && context.mounted) await _undoer(context, ref)();
            },
          ),
      ],
    );
  }

  static String _date(BuildContext context, WidgetRef ref, DateTime at) {
    final zone = ref.read(settingsProvider).place?.zoneId ?? 'UTC';
    final day = ref.read(servicesProvider).zones.dateAt(at, zone);
    return ref.formatter(context).fullDate(day);
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final List<String?>? tooLarge;
    try {
      tooLarge = await ref.read(backupProvider).export();
    } on Exception catch (error, stack) {
      ref.read(servicesProvider).log.add(error, stack);
      if (context.mounted) _show(context, l10n.exportFailed);
      return;
    }
    if (tooLarge == null || !context.mounted) return;
    _show(
      context,
      tooLarge.isEmpty
          ? l10n.exported
          : l10n.exportedWithout(tooLarge.join(' · ')),
    );
  }

  Future<void> _restore(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final text = await ref.read(servicesProvider).files.import();
    if (text == null || !context.mounted) return;
    final summary = UserBackup.summaryOf(text);
    if (summary == null) return _show(context, l10n.importFailed);
    final format = ref.formatter(context);
    final confirmed = await confirm(
      context,
      title: l10n.importSettings,
      action: l10n.restore,
      text: [
        if (summary.savedAt case final at?)
          l10n.backupFrom(_date(context, ref, at)),
        if (summary.counts case (
          :final alarms,
          :final bookmarks,
          :final readings,
        ))
          format.digits(
            '${l10n.navAlarms}: $alarms · ${l10n.bookmarks}: $bookmarks · '
            '${l10n.readings}: $readings',
          ),
        l10n.importHint,
        format.digits(l10n.undoForDays),
      ].join('\n\n'),
    );
    if (!confirmed || !context.mounted) return;
    await _replace(
      context,
      ref,
      () => ref.read(backupProvider).restore(text),
      done: l10n.imported,
    );
  }

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final undoHint = ref.formatter(context).digits(l10n.undoForDays);
    final confirmed = await confirm(
      context,
      action: l10n.resetSettings,
      text: '${l10n.resetConfirm}\n\n$undoHint',
    );
    if (!confirmed || !context.mounted) return;
    await _replace(context, ref, () async {
      await ref.read(backupProvider).reset();
      return true;
    }, done: l10n.settingsReset);
  }

  /// Runs [replace] and offers to take it back.
  Future<void> _replace(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function() replace, {
    required String done,
  }) async {
    final l10n = context.l10n;
    var succeeded = false;
    try {
      succeeded = await replace();
    } on Exception catch (error, stack) {
      // Without a way back, nothing is replaced.
      ref.read(servicesProvider).log.add(error, stack);
      if (context.mounted) _show(context, l10n.nothingReplaced);
      return;
    }
    if (!context.mounted) return;
    _show(
      context,
      succeeded ? done : l10n.importFailed,
      onUndo: succeeded ? _undoer(context, ref) : null,
    );
  }

  /// Takes back the last change. It works after this page has closed too.
  Future<void> Function() _undoer(BuildContext context, WidgetRef ref) {
    final AppLocalizations(:undone, :undoFailed) = context.l10n;
    final backup = ref.read(backupProvider);
    final messenger = ScaffoldMessenger.of(context);
    return () async {
      final succeeded = await backup.undo();
      messenger.showSnackBar(
        SnackBar(content: Text(succeeded ? undone : undoFailed)),
      );
    };
  }

  static void _show(
    BuildContext context,
    String message, {
    Future<void> Function()? onUndo,
  }) => ScaffoldMessenger.of(context).say(
    message,
    action: onUndo == null
        ? null
        : (label: context.l10n.undo, onTap: () => unawaited(onUndo())),
  );
}
