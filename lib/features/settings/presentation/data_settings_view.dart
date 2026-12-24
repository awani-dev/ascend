import 'package:ascend/core/confirm.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/backup_controller.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class DataSettingsView extends ConsumerWidget {
  const new({super.key});

  void _showMessage(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final services = ref.watch(servicesProvider);
    return SettingsColumn(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.upload_file_outlined),
          title: Text(l10n.exportSettings),
          subtitle: Text(l10n.exportHint),
          onTap: () async {
            final List<String?>? tooLarge;
            try {
              tooLarge = await ref.read(backupProvider).export();
            } on Exception catch (error, stack) {
              services.log.add(error, stack);
              if (context.mounted) _showMessage(context, l10n.exportFailed);
              return;
            }
            if (tooLarge == null || !context.mounted) return;
            _showMessage(
              context,
              tooLarge.isEmpty
                  ? l10n.exported
                  : l10n.exportedWithout(tooLarge.join(' · ')),
            );
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.download_outlined),
          title: Text(l10n.importSettings),
          subtitle: Text(l10n.importHint),
          onTap: () async {
            final text = await services.files.import();
            if (text == null || !context.mounted) return;
            final isBackup = await ref.read(backupProvider).restore(text);
            if (!context.mounted) return;
            _showMessage(context, isBackup ? l10n.imported : l10n.importFailed);
          },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.restart_alt_outlined),
          title: Text(l10n.resetSettings),
          subtitle: Text(l10n.resetHint),
          onTap: () async {
            final confirmed = await confirm(
              context,
              action: l10n.resetSettings,
              text: l10n.resetHint,
            );
            if (confirmed) {
              ref.change(
                (s) => AppSettings(
                  onboarded: true,
                  place: s.place,
                  display: DisplaySettings(language: s.display.language),
                  calculation: CalculationSettings.suggestedFor(
                    s.place?.countryCode,
                  ),
                  customSounds: s.customSounds,
                ),
              );
            }
          },
        ),
      ],
    );
  }
}
