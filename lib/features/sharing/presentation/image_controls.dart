import 'package:ascend/core/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// One line of the controls. The icon says what it changes.
class ImageTool extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.child,
    super.key,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const SizedBox(width: Space.xl),
      Tooltip(
        message: label,
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      const SizedBox(width: Space.sm),
      Expanded(child: child),
    ],
  );
}

/// A few choices that an icon can show, on half of the line.
class ImageSegments<T> extends StatelessWidget {
  const new(
    this.choices, {
    required this.chosen,
    required this.onChosen,
    this.direction,
    super.key,
  });

  final Map<T, (IconData, String)> choices;
  final T chosen;
  final ValueChanged<T> onChosen;
  final TextDirection? direction;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Directionality(
      textDirection: direction ?? Directionality.of(context),
      child: SegmentedButton(
        showSelectedIcon: false,
        style: const ButtonStyle(
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        segments: [
          for (final MapEntry(key: value, value: (icon, name))
              in choices.entries)
            ButtonSegment(value: value, tooltip: name, icon: Icon(icon)),
        ],
        selected: {chosen},
        onSelectionChanged: (all) => onChosen(all.single),
      ),
    ),
  );
}

/// Choices on one line that goes on beyond the edge. It opens where the chosen
/// one can be seen.
class ImageStrip extends StatefulWidget {
  const new({
    required this.chosen,
    required this.children,
    this.spacing = 0,
    super.key,
  });

  final int chosen;
  final double spacing;
  final List<Widget> children;

  @override
  State<ImageStrip> createState() => _ImageStripState();
}

class _ImageStripState extends State<ImageStrip> {
  final _first = GlobalKey();
  late final int _opensAt = widget.chosen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chosen = _first.currentContext;
      if (chosen == null) return;
      // Only this line: the controls must not scroll with it.
      Scrollable.of(chosen).position
          .ensureVisible(chosen.findRenderObject()!, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: .horizontal,
    padding: const EdgeInsetsDirectional.only(end: Space.xl),
    child: Row(
      spacing: widget.spacing,
      children: [
        for (final (i, child) in widget.children.indexed)
          KeyedSubtree(key: i == _opensAt ? _first : ValueKey(i), child: child),
      ],
    ),
  );
}
