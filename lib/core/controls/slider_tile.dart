import 'dart:async';

import 'package:ascend/core/controls/setting_row.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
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

/// A number in one row. A tap opens the slider for it.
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
    this.below,
    super.key,
  });

  final String label;

  /// What it does, above the slider.
  final String? hint;
  final double value;
  final String Function(double value) format;
  final double min;
  final double max;
  final double step;
  final double defaultValue;
  final ValueChanged<double> onChanged;

  /// What else belongs to it, below the slider.
  final Widget? below;

  @override
  Widget build(BuildContext context) => SettingRow(
    label: label,
    value: format(value),
    onTap: () {
      var shown = value;
      unawaited(
        showSheet<void>(
          context,
          (_) => PartSheet(
            title: label,
            hint: hint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StatefulBuilder(
                  builder: (_, setState) => _SliderEditor(
                    tile: this,
                    value: shown,
                    onChanged: (value) {
                      setState(() => shown = value);
                      onChanged(value);
                    },
                  ),
                ),
                ?below,
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// The slider of [tile] with its value, a button for each single step, and a
/// reset.
class _SliderEditor extends StatelessWidget {
  const new({required this.tile, required this.value, required this.onChanged});

  final SliderTile tile;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final SliderTile(:label, :format, :min, :max, :step) = tile;
    void move(int direction) =>
        onChanged(nextStep(value, direction, step: step, min: min, max: max));
    return Column(
      children: [
        // The reset stands beside the value without moving it from the middle.
        Row(
          children: [
            const SizedBox(width: kMinInteractiveDimension),
            Expanded(
              // The slider reads the value out.
              child: ExcludeSemantics(
                child: Text(
                  format(value),
                  textAlign: TextAlign.center,
                  style: titleStyle(theme.textTheme.displaySmall)?.copyWith(
                    color: theme.colorScheme.primary,
                    fontFeatures: tabularFigures,
                  ),
                ),
              ),
            ),
            ResetButton(
              label: label,
              isDefault: value == tile.defaultValue,
              onReset: () => onChanged(tile.defaultValue),
            ),
          ],
        ),
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: l10n.decrease(label),
              onPressed: value <= min ? null : () => move(-1),
              icon: const Icon(Icons.remove_outlined),
            ),
            Expanded(
              // One stop for screen readers: name and value.
              child: MergeSemantics(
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
            ),
            IconButton.filledTonal(
              tooltip: l10n.increase(label),
              onPressed: value >= max ? null : () => move(1),
              icon: const Icon(Icons.add_outlined),
            ),
          ],
        ),
      ],
    );
  }
}

/// A volume, with a button to hear it.
class VolumeTile extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    // What the slider was last set to, as the row below the sheet knows the
    // value of when it was opened.
    var shown = value;
    return SliderTile(
      label: label,
      hint: hint,
      value: value.toDouble(),
      format: (v) => format.percent(v / 100),
      min: min.toDouble(),
      max: 100,
      step: 5,
      defaultValue: 100,
      onChanged: (v) {
        shown = v.round();
        onChanged(shown);
      },
      below: _ListenButton(soundId: soundId, volume: () => shown),
    );
  }
}

class _ListenButton extends ConsumerStatefulWidget {
  const new({required this.soundId, required this.volume});

  final String soundId;
  final int Function() volume;

  @override
  ConsumerState<_ListenButton> createState() => _ListenButtonState();
}

class _ListenButtonState extends ConsumerState<_ListenButton> {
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
            ? ref.read(servicesProvider).files.sounds.path(id)
            : null,
        volume: widget.volume(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.sm),
    child: OutlinedButton.icon(
      onPressed: _listen,
      icon: const Icon(Icons.volume_up_outlined),
      label: Text(context.l10n.listen),
    ),
  );
}
