import 'dart:math';

import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/providers.dart';
import 'package:material_ui/material_ui.dart';

/// Chooses verses of a surah with [count] verses, from [first] to [last].
class VerseRange extends StatelessWidget {
  const new({
    required this.count,
    required this.first,
    required this.last,
    required this.onChanged,
    super.key,
  });

  final int count;
  final int first;
  final int last;
  final void Function(int first, int last) onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NumberSlider(
        label: context.l10n.fromVerse,
        value: first,
        max: count,
        defaultValue: 1,
        onChanged: (first) => onChanged(first, max(last, first)),
      ),
      NumberSlider(
        label: context.l10n.toVerse,
        value: last,
        max: count,
        defaultValue: count,
        onChanged: (last) => onChanged(min(first, last), last),
      ),
    ],
  );
}
