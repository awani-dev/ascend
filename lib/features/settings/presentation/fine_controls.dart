import 'dart:async';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/presentation/haptics.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The next multiple of [step] in [direction], so 7 goes to 10 and not 12.
double nextStep(
  double value,
  int direction, {
  required double step,
  required double min,
  required double max,
}) {
  final target = direction > 0
      ? ((value / step).floor() + 1) * step
      : ((value / step).ceil() - 1) * step;
  return target.clamp(min, max);
}

/// Puts one setting back. Takes up its room even while there is nothing to
/// reset, so the row does not jump.
class ResetButton extends StatelessWidget {
  const new({
    required this.label,
    required this.isDefault,
    required this.onReset,
    super.key,
  });

  final String label;
  final bool isDefault;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) => Visibility(
    visible: !isDefault,
    maintainSize: true,
    maintainAnimation: true,
    maintainState: true,
    child: IconButton(
      tooltip: context.l10n.resetToDefault(label),
      onPressed: onReset,
      icon: const Icon(Icons.restart_alt_outlined, size: 20),
    ),
  );
}

/// A slider with its value, a button for each single step, and a reset.
class SliderTile extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.format,
    required this.min,
    required this.max,
    required this.defaultValue,
    required this.onChanged,
    this.step = 1,
    super.key,
  });

  final String label;
  final double value;
  final String Function(double value) format;
  final double min;
  final double max;
  final double step;
  final double defaultValue;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    void move(int direction) =>
        onChanged(nextStep(value, direction, step: step, min: min, max: max));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The value moves below the label when large text needs the room.
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(label, style: theme.textTheme.bodyLarge),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    // The slider reads the value out.
                    child: ExcludeSemantics(
                      child: Text(
                        format(value),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  ResetButton(
                    label: label,
                    isDefault: value == defaultValue,
                    onReset: () => onChanged(defaultValue),
                  ),
                ],
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                tooltip: l10n.decrease(label),
                onPressed: value <= min ? null : () => move(-1),
                icon: const Icon(Icons.remove_outlined),
              ),
              Expanded(
                child: Semantics(
                  label: label,
                  child: SliderTheme(
                    data: SliderTheme.of(
                      context,
                    ).copyWith(tickMarkShape: SliderTickMarkShape.noTickMark),
                    child: Slider(
                      min: min,
                      max: max,
                      divisions: ((max - min) / step).round(),
                      value: value.clamp(min, max),
                      semanticFormatterCallback: format,
                      onChanged: onChanged,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.increase(label),
                onPressed: value >= max ? null : () => move(1),
                icon: const Icon(Icons.add_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A volume, with a button to hear it.
class VolumeTile extends ConsumerStatefulWidget {
  const new({
    required this.label,
    required this.value,
    required this.min,
    required this.soundId,
    required this.onChanged,
    super.key,
  });

  final String label;
  final int value;
  final int min;
  final String soundId;
  final ValueChanged<int> onChanged;

  @override
  ConsumerState<VolumeTile> createState() => _VolumeTileState();
}

class _VolumeTileState extends ConsumerState<VolumeTile> {
  // Kept, as ref cannot be used while disposing.
  late final DevicePlatform _device;

  @override
  void initState() {
    super.initState();
    _device = ref.read(servicesProvider).device;
  }

  @override
  void dispose() {
    unawaited(_device.stopPreview());
    super.dispose();
  }

  void _listen() {
    final id = widget.soundId;
    final isCustom = ref.read(settingsProvider).customSounds.containsKey(id);
    unawaited(
      _device.previewSound(
        id,
        customPath: isCustom
            ? ref.read(servicesProvider).files.soundPath(id)
            : null,
        volume: widget.value,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final format = ref.formatter(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTile(
          label: widget.label,
          value: widget.value.toDouble(),
          format: (v) => format.percent(v / 100),
          min: widget.min.toDouble(),
          max: 100,
          step: 5,
          defaultValue: 100,
          onChanged: (v) => widget.onChanged(v.round()),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: _listen,
            icon: const Icon(Icons.volume_up_outlined),
            label: Text(context.l10n.listen),
          ),
        ),
      ],
    );
  }
}

/// The current font. Opens a list where each font shows [sample] in itself.
class FontTile<T extends AppFont> extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.fonts,
    required this.sample,
    required this.onChanged,
    this.isArabic = true,
    this.hint,
    super.key,
  });

  final String label;
  final T value;

  /// The first one is the default.
  final List<T> fonts;
  final String sample;
  final bool isArabic;
  final String? hint;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(value.label ?? context.l10n.phoneFont),
    trailing: ResetButton(
      label: label,
      isDefault: value == fonts.first,
      onReset: () => onChanged(fonts.first),
    ),
    onTap: () async {
      final picked = await showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _FontSheet(
          label: label,
          value: value,
          fonts: fonts,
          sample: sample,
          isArabic: isArabic,
          hint: hint,
        ),
      );
      if (picked != null) onChanged(picked);
    },
  );
}

/// Every font in its own letters. Closes with the one that was tapped.
class _FontSheet<T extends AppFont> extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.fonts,
    required this.sample,
    required this.isArabic,
    required this.hint,
  });

  final String label;
  final T value;
  final List<T> fonts;
  final String sample;
  final bool isArabic;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(label, style: theme.textTheme.titleLarge),
            ),
            if (hint case final hint?)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                child: Text(
                  hint,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            for (final font in fonts) ...[
              _FontOption(
                name: [
                  font.label ?? l10n.phoneFont,
                  if (font == fonts.first) l10n.defaultLabel,
                ].join(' · '),
                sample: Text(
                  sample,
                  textDirection: isArabic ? TextDirection.rtl : null,
                  style: isArabic
                      ? fontStyle(font, 26, height: 1.8)
                      : TextStyle(fontFamily: font.family, fontSize: 18),
                ),
                selected: font == value,
                onTap: () => Navigator.of(context).pop(font),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}

class _FontOption extends StatelessWidget {
  const new({
    required this.name,
    required this.sample,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Widget sample;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = selected ? colors.onPrimaryContainer : colors.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                    if (selected) Icon(Icons.check_outlined, color: color),
                  ],
                ),
                DefaultTextStyle.merge(
                  style: TextStyle(color: color),
                  child: sample,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _arabicSample =
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ';

/// The font and size of the athkar, with a sample that changes as you drag.
class AthkarTextSettings extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final appearance = ref.watch(settingsProvider.select((s) => s.appearance));
    void set(AppearanceSettings value) =>
        ref.change((s) => s.copyWith(appearance: value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FontTile<ArabicFont>(
          label: l10n.arabicFont,
          value: appearance.arabicFont,
          fonts: ArabicFont.values,
          sample: _arabicSample,
          onChanged: (v) => set(appearance.copyWith(arabicFont: v)),
        ),
        SliderTile(
          label: l10n.textSize,
          value: appearance.athkarFontSize,
          format: (v) => format.digits(v.round()),
          min: AppearanceSettings.minAthkarFont,
          max: AppearanceSettings.maxAthkarFont,
          defaultValue: AppearanceSettings.defaultAthkarFont,
          onChanged: (v) => set(appearance.copyWith(athkarFontSize: v)),
        ),
        ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              _arabicSample,
              key: const ValueKey('athkar-sample'),
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              // The same style as the reading page.
              style: ref.arabicStyle(
                _arabicSample,
                appearance.athkarFontSize,
                height: 1.95,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Vibration while counting. Moving the slider gives a pulse of that strength.
class HapticSettingsView extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final athkar = ref.watch(settingsProvider.select((s) => s.athkar));
    final haptics = athkar.haptics;
    final supported = ref.watch(canVibrateProvider).value ?? true;
    void set(HapticSettings value) => ref.change(
      (s) => s.copyWith(athkar: s.athkar.copyWith(haptics: value)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingSwitch(
          title: l10n.haptics,
          subtitle: supported ? null : l10n.hapticUnsupported,
          value: haptics.enabled && supported,
          onChanged: supported
              ? (v) => set(haptics.copyWith(enabled: v))
              : null,
        ),
        if (haptics.enabled && supported) ...[
          SliderTile(
            label: l10n.hapticStrength,
            value: haptics.intensity.toDouble(),
            format: (v) => v == 0 ? l10n.off : format.percent(v / 100),
            min: 0,
            max: 100,
            step: 5,
            defaultValue: HapticSettings.defaultIntensity.toDouble(),
            onChanged: (v) {
              set(haptics.copyWith(intensity: v.round()));
              ref.read(hapticsProvider).preview(v.round());
            },
          ),
          SettingSwitch(
            title: l10n.hapticMilestones,
            subtitle: l10n.hapticMilestonesHint,
            value: haptics.milestonesOnly,
            onChanged: (v) => set(haptics.copyWith(milestonesOnly: v)),
          ),
          if (ref.watch(servicesProvider).device.isAndroid)
            SettingSwitch(
              title: l10n.hapticFollow,
              subtitle: l10n.hapticFollowHint,
              value: haptics.followSystem,
              onChanged: (v) => set(haptics.copyWith(followSystem: v)),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.hapticHint,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Asks for a whole number. [suggestions] are picked with one tap.
Future<int?> askNumber(
  BuildContext context, {
  required String title,
  required int value,
  required int min,
  required int max,
  String? unit,
  Map<int, String> suggestions = const {},
}) => showDialog<int>(
  context: context,
  builder: (_) => _NumberDialog(
    title: title,
    value: value,
    min: min,
    max: max,
    unit: unit,
    suggestions: suggestions,
  ),
);

class _NumberDialog extends ConsumerStatefulWidget {
  const new({
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.unit,
    required this.suggestions,
  });

  final String title;
  final int value;
  final int min;
  final int max;
  final String? unit;
  final Map<int, String> suggestions;

  @override
  ConsumerState<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends ConsumerState<_NumberDialog> {
  late final _text = TextEditingController(text: '${widget.value}');

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// The number typed, in Latin or Arabic digits, if it is in range.
  int? get _number {
    const zero = 0x660;
    final latin = String.fromCharCodes([
      for (final unit in _text.text.runes)
        if (unit >= zero && unit <= zero + 9) unit - zero + 0x30 else unit,
    ]);
    final number = int.tryParse(latin);
    return number == null || number < widget.min || number > widget.max
        ? null
        : number;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final number = _number;
    void save() => Navigator.of(context).pop(number);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _text,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
              LengthLimitingTextInputFormatter('${widget.max}'.length),
            ],
            decoration: InputDecoration(
              suffixText: widget.unit,
              helperText: format.digits(
                l10n.numberRange('${widget.min}', '${widget.max}'),
              ),
            ),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (number != null) save();
            },
          ),
          if (widget.suggestions.isNotEmpty) ...[
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                for (final MapEntry(key: option, value: text)
                    in widget.suggestions.entries)
                  ActionChip(
                    label: Text(text),
                    onPressed: () => Navigator.of(context).pop(option),
                  ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: number == null ? null : save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
