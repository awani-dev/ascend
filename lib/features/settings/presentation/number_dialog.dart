import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
