import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// One switch for the whole app, so it stands with the text of the athkar as
/// well as with that of the Quran.
class TranslationSwitch extends ConsumerWidget {
  const new({this.hint, super.key});
  final String? hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingSwitch(
    title: context.l10n.translation,
    subtitle: hint ?? context.l10n.translationHint,
    value: ref.showsTranslation(context),
    onChanged: (v) => ref.change(
      (s) => s.copyWith(appearance: s.appearance.copyWith(showsTranslation: v)),
    ),
  );
}

class TransliterationSwitch extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => SettingSwitch(
    title: context.l10n.transliteration,
    subtitle: context.l10n.transliterationHint,
    value: ref.showsTransliteration(context),
    onChanged: (v) => ref.change(
      (s) => s.copyWith(
        appearance: s.appearance.copyWith(showsTransliteration: v),
      ),
    ),
  );
}
