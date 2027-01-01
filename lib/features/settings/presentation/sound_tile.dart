import 'dart:async';

import 'package:ascend/core/confirm.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/platform/user_files.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Bundled tone ids in display order.
const bundledSounds = ['chime', 'soft', 'dawn'];

/// Sound picker with preview and an "add from device" option.
class SoundTile extends ConsumerWidget {
  const new({required this.soundId, required this.onChanged, super.key});

  final String soundId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final custom = ref.watch(settingsProvider.select((s) => s.customSounds));
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(context.l10n.sound),
      subtitle: Text(soundName(context, custom, soundId)),
      trailing: choiceIcon,
      onTap: () async {
        final picked = await pickAlarmSound(context, ref, soundId);
        if (picked != null) onChanged(picked);
      },
    );
  }
}

/// Lets the user listen to the sounds and choose one.
Future<String?> pickAlarmSound(
  BuildContext context,
  WidgetRef ref,
  String current,
) async {
  final device = ref.read(servicesProvider).device;
  final picked = await showDialog<String>(
    context: context,
    builder: (_) => _SoundDialog(initial: current),
  );
  await device.stopPreview();
  return picked;
}

String soundName(BuildContext context, Map<String, String> custom, String id) =>
    switch (id) {
      'chime' => context.l10n.soundChime,
      'soft' => context.l10n.soundSoft,
      'dawn' => context.l10n.soundDawn,
      _ => custom[id] ?? context.l10n.soundChime,
    };

class _SoundDialog extends ConsumerStatefulWidget {
  const new({required this.initial});
  final String initial;

  @override
  ConsumerState<_SoundDialog> createState() => _SoundDialogState();
}

class _SoundDialogState extends ConsumerState<_SoundDialog> {
  late String _selected = widget.initial;

  void _select(String id) {
    setState(() => _selected = id);
    final services = ref.read(servicesProvider);
    final isCustom = ref.read(settingsProvider).customSounds.containsKey(id);
    unawaited(
      services.device.previewSound(
        id,
        customPath: isCustom ? services.files.sounds.path(id) : null,
      ),
    );
  }

  Future<void> _add() async {
    final services = ref.read(servicesProvider);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.soundFailed;
    final PickedFile? picked;
    try {
      picked = await services.files.pickSound();
    } on Exception catch (error, stack) {
      services.log.add(error, stack);
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      return;
    }
    if (picked case (:final id, :final name) when mounted) {
      await ref
          .read(settingsProvider.notifier)
          .change(
            (s) => s.copyWith(customSounds: {...s.customSounds, id: name}),
          );
      if (mounted) _select(id);
    }
  }

  Future<void> _delete(String id, String name) async {
    final l10n = context.l10n;
    final confirmed = await confirm(
      context,
      title: l10n.deleteSound(name),
      action: l10n.deleteLabel,
      text: l10n.deleteSoundHint(l10n.soundChime),
    );
    if (!confirmed || !mounted) return;
    final services = ref.read(servicesProvider);
    await services.device.stopPreview();
    if (!mounted) return;
    if (_selected == id) setState(() => _selected = bundledSounds.first);
    await ref
        .read(settingsProvider.notifier)
        .change(
          (s) => s.copyWith(customSounds: {...s.customSounds}..remove(id)),
        );
    await services.files.sounds.delete(id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final custom = ref.watch(settingsProvider.select((s) => s.customSounds));
    return AlertDialog(
      title: Text(l10n.sound),
      contentPadding: const EdgeInsets.symmetric(vertical: 12),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            RadioGroup<String>(
              groupValue: _selected,
              onChanged: (id) => _select(id ?? _selected),
              child: Column(
                children: [
                  for (final id in [...bundledSounds, ...custom.keys])
                    RadioListTile<String>(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                      // Tapping the chosen one plays it again.
                      toggleable: true,
                      value: id,
                      title: Text(soundName(context, custom, id)),
                      secondary: switch (custom[id]) {
                        final name? => IconButton(
                          tooltip: '${l10n.deleteLabel}: $name',
                          onPressed: () => unawaited(_delete(id, name)),
                          icon: const Icon(Icons.delete_outlined),
                        ),
                        null => null,
                      },
                    ),
                ],
              ),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: const Icon(Icons.add_outlined),
              title: Text(l10n.pickAudio),
              onTap: () => unawaited(_add()),
            ),
            if (!ref.watch(servicesProvider).device.isAndroid)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(l10n.iosSoundLimit),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_selected),
          child: Text(l10n.choose),
        ),
      ],
    );
  }
}
