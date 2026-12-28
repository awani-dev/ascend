import 'dart:async';

import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/format.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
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
    this.hint,
    super.key,
  });

  final String label;

  /// What it does, below the row.
  final String? hint;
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
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The buttons move below the label when large text needs the room.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Read as one: what it is and what it does.
            Semantics(
              label: hint == null ? null : '$label. $hint',
              excludeSemantics: hint != null,
              child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // At the start, so that the last button meets the edge while
                // there is nothing to reset.
                if (defaultValue case final normal?)
                  ResetButton(
                    label: label,
                    isDefault: value == normal,
                    onReset: () => onChanged(normal),
                  ),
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
              ],
            ),
          ],
        ),
        if (hint case final hint?) ExcludeSemantics(child: HintText(hint)),
      ],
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
    this.hint,
    super.key,
  });

  final String label;

  /// What it does, below the choice.
  final String? hint;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: ChoiceSubtitle(options[value] ?? '', hint: hint),
    trailing: choiceIcon,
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

/// The choice made in a row, and what it does. The choice stands out only
/// beside an explanation, where the two could be taken for one sentence.
class ChoiceSubtitle extends StatelessWidget {
  const new(this.choice, {this.hint, super.key});

  final String choice;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final hint = this.hint;
    if (hint == null) return Text(choice);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          choice,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        const SizedBox(height: 2),
        Text(hint),
      ],
    );
  }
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
      SectionHeading(
        widget.title,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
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
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.sm,
        children: [Text(format.minuteOfDay(value)), choiceIcon],
      ),
      onTap: () async {
        final picked = await pickTime(context, format, value);
        if (picked != null) onChanged(picked);
      },
    );
  }
}

/// Opens the time picker of the system, with the clock the user picked.
Future<MinuteOfDay?> pickTime(
  BuildContext context,
  Formatter format,
  MinuteOfDay current,
) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(alwaysUse24HourFormat: format.uses24Hours),
      child: child!,
    ),
  );
  return picked == null ? null : MinuteOfDay(picked.hour * 60 + picked.minute);
}
