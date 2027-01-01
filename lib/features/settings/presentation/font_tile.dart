import 'dart:async';

import 'package:ascend/core/confirm.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/platform/user_files.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

extension on WidgetRef {
  void _choose(String? font) => change(
    (s) => s.copyWith(appearance: s.appearance.copyWith(font: () => font)),
  );
}

/// The font of the app. Opens a list with the one it comes with and those the
/// user added.
class FontTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final added = settings.customFonts[settings.appearance.font];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.font),
      subtitle: Text(added ?? appFonts(settings.display.language).first),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ResetButton(
            label: l10n.font,
            isDefault: added == null,
            onReset: () => ref._choose(null),
          ),
          choiceIcon,
        ],
      ),
      onTap: () async {
        // Each name in the list is written in its own font.
        final files = ref.read(servicesProvider).files;
        await settings.customFonts.keys.map(files.loadFont).wait;
        if (context.mounted) {
          await showSheet<void>(context, (_) => const _FontSheet());
        }
      },
    );
  }
}

class _FontSheet extends ConsumerWidget {
  const new();

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final services = ref.read(servicesProvider);
    final messenger = ScaffoldMessenger.of(context);
    final route = ModalRoute.of(context);
    final failed = context.l10n.fontFailed;
    final PickedFile? picked;
    try {
      picked = await services.files.pickFont();
      if (picked == null) return;
      await services.files.loadFont(picked.id);
    } on Exception catch (error, stack) {
      services.log.add(error, stack);
      // The message would be hidden behind the sheet.
      route?.closeIfOpen();
      messenger.say(failed);
      return;
    }
    if (!context.mounted) return;
    final (:id, :name) = picked;
    ref
      ..change((s) => s.copyWith(customFonts: {...s.customFonts, id: name}))
      .._choose(id);
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    String id,
    String name,
  ) async {
    final l10n = context.l10n;
    final confirmed = await confirm(
      context,
      title: l10n.deleteSound(name),
      action: l10n.deleteLabel,
      text: l10n.deleteFontHint,
    );
    if (!confirmed || !context.mounted) return;
    if (ref.read(settingsProvider).appearance.font == id) ref._choose(null);
    ref.change((s) => s.copyWith(customFonts: {...s.customFonts}..remove(id)));
    await ref.read(servicesProvider).files.fonts.delete(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final chosen = settings.customFonts.containsKey(settings.appearance.font)
        ? settings.appearance.font
        : null;
    Widget option(String? id, String name) => RadioListTile<String?>(
      value: id,
      title: Text(
        id == null ? '$name · ${l10n.defaultLabel}' : name,
        style: TextStyle(fontFamily: id ?? name),
      ),
      subtitle: Text(
        '${l10n.fajr} · ${l10n.maghrib} · 0123456789',
        style: TextStyle(fontFamily: id ?? name),
      ),
      secondary: id == null
          ? null
          : IconButton(
              tooltip: '${l10n.deleteLabel}: $name',
              onPressed: () => unawaited(_delete(context, ref, id, name)),
              icon: const Icon(Icons.delete_outlined),
            ),
    );
    return SheetBody(
      padding: const EdgeInsets.only(bottom: Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(
            l10n.font,
            padding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          const SizedBox(height: Space.sm),
          RadioGroup<String?>(
            groupValue: chosen,
            onChanged: ref._choose,
            child: Column(
              children: [
                option(null, appFonts(settings.display.language).first),
                for (final MapEntry(key: id, value: name)
                    in settings.customFonts.entries)
                  option(id, name),
              ],
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: const Icon(Icons.add_outlined),
            // The names of the fonts begin behind a round button.
            horizontalTitleGap: Space.lg + 8,
            title: Text(l10n.addFont),
            subtitle: Text(l10n.addFontHint),
            onTap: () => unawaited(_add(context, ref)),
          ),
        ],
      ),
    );
  }
}
