import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/open_link.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/presentation/settings_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.privacyPolicy),
          subtitle: Text(l10n.privacyPolicyHint),
          trailing: const Icon(Icons.open_in_new_outlined),
          // Google Play asks for this link. The page is on the branch gh-pages.
          onTap: () => unawaited(
            openLink(context, ref, 'awani-dev.github.io/ascend/privacy/'),
          ),
        ),
        SettingsHeading(l10n.credits),
        // Proper names and license titles, the same in every language.
        for (final (name, detail) in const [
          ('SIL Open Font License 1.1', 'Cairo, Inter'),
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
