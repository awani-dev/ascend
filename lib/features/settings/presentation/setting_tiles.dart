import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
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
