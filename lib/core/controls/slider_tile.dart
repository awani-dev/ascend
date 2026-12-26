import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/platform/device_platform.dart';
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
    this.hint,
    super.key,
  });

  final String label;

  /// What it does, between the label and the slider.
  final String? hint;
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
                  ResetButton(
                    label: label,
                    isDefault: value == defaultValue,
                    onReset: () => onChanged(defaultValue),
                  ),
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
                ],
              ),
            ],
          ),
          // The slider reads it out.
          if (hint case final hint?) ExcludeSemantics(child: HintText(hint)),
          Row(
            children: [
              IconButton(
                tooltip: l10n.decrease(label),
                onPressed: value <= min ? null : () => move(-1),
                icon: const Icon(Icons.remove_outlined),
              ),
              Expanded(
                // One stop for screen readers: name, value and explanation.
                child: MergeSemantics(
                  child: Semantics(
                    label: label,
                    hint: hint,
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

/// Chooses a whole number from 1 to [max], such as a page or a verse.
class NumberSlider extends ConsumerWidget {
  const new({
    required this.label,
    required this.value,
    required this.max,
    required this.defaultValue,
    required this.onChanged,
    super.key,
  });

  final String label;
  final int value;
  final int max;
  final int defaultValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return SliderTile(
      label: label,
      value: value.toDouble(),
      format: (v) => format.digits(v.round()),
      min: 1,
      max: max.toDouble(),
      defaultValue: defaultValue.toDouble(),
      onChanged: (v) => onChanged(v.round()),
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
    required this.hint,
    super.key,
  });

  final String label;
  final String hint;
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
          hint: widget.hint,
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
