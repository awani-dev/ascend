import 'package:ascend/core/confirm.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/backup_controller.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

class DataSettingsView extends ConsumerWidget {
  const new({super.key});

  void _say(BuildContext context, String message) =>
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
              if (context.mounted) _say(context, l10n.exportFailed);
              return;
            }
            if (tooLarge == null || !context.mounted) return;
            _say(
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
            _say(context, isBackup ? l10n.imported : l10n.importFailed);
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

final _versionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

class AboutSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final version = ref.watch(_versionProvider).value ?? '';
    return SettingsColumn(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.version),
          subtitle: Text(version),
        ),
        Text(l10n.offlinePromise),
        SettingsHeading(l10n.credits),
        // Proper names and license titles, the same in every language.
        for (final (name, detail) in const [
          ('Tanzil Project', 'Quran text (Uthmani 1.1), tanzil.net, CC BY 3.0'),
          (
            'SIL Open Font License 1.1',
            'Amiri, Amiri Quran, Scheherazade New, Lateef, Harmattan, '
                'Noto Naskh Arabic, Noto Kufi Arabic, Markazi Text, '
                'IBM Plex Sans Arabic, Aref Ruqaa, Cairo, Tajawal, Figtree, '
                'Atkinson Hyperlegible, Lora, Inter, Nunito, Lexend',
          ),
          ('Hisn al-Muslim', 'Saʿid b. ʿAli b. Wahf al-Qahtani'),
          ('Seen-Arabic', 'Morning and Evening Adhkar DB, MIT'),
          ('muslim_data_flutter', 'Hisn al-Muslim data, Apache 2.0'),
          ('GeoNames', 'City database, geonames.org, CC BY 4.0'),
          ('adhan_dart', 'Prayer-time astronomy, MIT'),
          ('hijri_core', 'Umm al-Qura table, MIT'),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            subtitle: Text(detail),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
              applicationVersion: version,
            ),
            child: Text(l10n.licenses),
          ),
        ),
      ],
    );
  }
}
