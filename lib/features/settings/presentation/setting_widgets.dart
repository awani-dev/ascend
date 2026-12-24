import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/settings/presentation/fine_controls.dart';
import 'package:ascend/platform/user_files.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A number with minus and plus buttons.
class StepperTile extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.text,
    required this.max,
    required this.onChanged,
    this.min = 0,
    this.step = 1,
    this.defaultValue,
    super.key,
  });

  final String label;
  final int value;

  /// Formatted [value].
  final String text;
  final int min;
  final int max;
  final int step;

  /// Adds a reset button when given.
  final int? defaultValue;
  final ValueChanged<int> onChanged;

  void _move(int direction) => onChanged(
    nextStep(
      value.toDouble(),
      direction,
      step: step.toDouble(),
      min: min.toDouble(),
      max: max.toDouble(),
    ).round(),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: SizedBox(
      width: double.infinity,
      // The buttons move below the label when large text needs the room.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyLarge),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: context.l10n.decrease(label),
                onPressed: value <= min ? null : () => _move(-1),
                icon: const Icon(Icons.remove_outlined),
              ),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 64),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(text)),
                ),
              ),
              IconButton(
                tooltip: context.l10n.increase(label),
                onPressed: value >= max ? null : () => _move(1),
                icon: const Icon(Icons.add_outlined),
              ),
              if (defaultValue case final normal?)
                ResetButton(
                  label: label,
                  isDefault: value == normal,
                  onReset: () => onChanged(normal),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// A row that opens a list of choices.
class ChoiceTile<T extends Object> extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    super.key,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(options[value] ?? ''),
    onTap: () async {
      final picked = await showChoices(
        context,
        title: label,
        value: value,
        options: options,
      );
      if (picked != null) onChanged(picked);
    },
  );
}

/// A sheet with one choice per row. It opens at the current one, since some
/// lists are longer than the screen.
Future<T?> showChoices<T extends Object>(
  BuildContext context, {
  required String title,
  required T value,
  required Map<T, String> options,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _Choices(title: title, value: value, options: options),
);

class _Choices<T extends Object> extends StatefulWidget {
  const new({required this.title, required this.value, required this.options});

  final String title;
  final T value;
  final Map<T, String> options;

  @override
  State<_Choices<T>> createState() => _ChoicesState<T>();
}

class _ChoicesState<T extends Object> extends State<_Choices<T>> {
  final _current = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_current.currentContext case final row?) {
        Scrollable.ensureVisible(row, alignment: 0.5);
      }
    });
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
        child: Text(
          widget.title,
          style: context.titleFont(Theme.of(context).textTheme.titleLarge),
        ),
      ),
      Flexible(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
          ),
          child: RadioGroup<T>(
            groupValue: widget.value,
            onChanged: (picked) => Navigator.of(context).pop(picked),
            child: Column(
              children: [
                for (final MapEntry(key: option, value: text)
                    in widget.options.entries)
                  RadioListTile<T>(
                    key: option == widget.value ? _current : null,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    value: option,
                    title: Text(text),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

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
      onTap: () async {
        final device = ref.read(servicesProvider).device;
        final picked = await showDialog<String>(
          context: context,
          builder: (_) => _SoundDialog(initial: soundId),
        );
        await device.stopPreview();
        if (picked != null) onChanged(picked);
      },
    );
  }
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
        customPath: isCustom ? services.files.soundPath(id) : null,
      ),
    );
  }

  Future<void> _add() async {
    final services = ref.read(servicesProvider);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.soundFailed;
    final PickedSound? picked;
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteSound(name)),
        content: Text(context.l10n.deleteSoundHint(context.l10n.soundChime)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(context.l10n.deleteLabel),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !mounted) return;
    final services = ref.read(servicesProvider);
    await services.device.stopPreview();
    if (!mounted) return;
    if (_selected == id) setState(() => _selected = bundledSounds.first);
    await ref
        .read(settingsProvider.notifier)
        .change(
          (s) => s.copyWith(customSounds: {...s.customSounds}..remove(id)),
        );
    await services.files.deleteSound(id);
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

/// A time on the clock that opens the system time picker.
class TimeTile extends ConsumerWidget {
  const new({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final MinuteOfDay value;
  final ValueChanged<MinuteOfDay> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(ref.formatter(context).minuteOfDay(value)),
    onTap: () async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: value.hour, minute: value.minute),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: ref.read(settingsProvider).display.use24Hour,
          ),
          child: child!,
        ),
      );
      if (picked != null) {
        onChanged(MinuteOfDay(picked.hour * 60 + picked.minute));
      }
    },
  );
}
