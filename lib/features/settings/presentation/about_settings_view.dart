import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The version of the installed app, with its build.
final versionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

class AboutSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final version = ref.watch(versionProvider).value ?? '';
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
