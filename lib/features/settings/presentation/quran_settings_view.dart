import 'dart:async';

import 'package:ascend/core/controls/reset_page.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/quran_text_settings.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/quran/presentation/readings_sheet.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/zad/presentation/zad_settings_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class QuranSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final quran = ref.watch(settingsProvider.select((s) => s.quran));
    final hasZad = ref.watch(settingsProvider.select((s) => s.zad.isShown));
    final reading = ref.watch(readingsProvider).value?.current;
    void set(QuranSettings value) =>
        ref.change((s) => s.copyWith(quran: value));
    return SettingsColumn(
      children: [
        SettingsHeading(l10n.textAndPage),
        const QuranTextSettings(),
        SettingsHeading(l10n.zad),
        SettingSwitch(
          title: l10n.showZad,
          subtitle: hasZad ? l10n.zadLine : l10n.zadHidden,
          value: hasZad,
          onChanged: (v) =>
              ref.change((s) => s.copyWith(zad: s.zad.copyWith(isShown: v))),
        ),
        if (hasZad) const ZadSettingsView(),
        SettingsHeading(l10n.navQuran),
        SettingSwitch(
          title: l10n.keepAwake,
          subtitle: l10n.keepAwakeHint,
          value: quran.keepAwake,
          onChanged: (v) => set(quran.copyWith(keepAwake: v)),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.readings),
          subtitle: reading == null ? null : Text(reading.nameIn(context)),
          trailing: choiceIcon,
          onTap: () => unawaited(showReadingsSheet(context)),
        ),
        const SettingsBreak(),
        ResetPage(
          (s, other) => s.copyWith(
            // Which commentary was read last is not a setting of this page.
            quran: other.quran.copyWith(meaning: s.quran.meaning),
            zad: other.zad,
            appearance: s.appearance.withWordsOf(
              other.appearance,
              TextPlace.quran,
            ),
          ),
        ),
      ],
    );
  }
}
