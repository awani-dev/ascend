import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A [Column] that fills the height it is asked for: its children and the gaps
/// between them all grow by the same factor. A child that is one as well hands
/// the room on to its own children.
class RoomyColumn extends MultiChildRenderObjectWidget {
  const new({
    required super.children,
    this.spacing = 0,
    this.keepsScale = false,
    super.key,
  });

  final double spacing;

  /// Whether what is in it keeps its size for now, however much there is.
  final bool keepsScale;

  @override
  RenderRoomyColumn createRenderObject(BuildContext context) =>
      RenderRoomyColumn(spacing, keepsScale: keepsScale);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderRoomyColumn renderObject,
  ) => renderObject
    ..spacing = spacing
    ..keepsScale = keepsScale;
}

class _Place extends ContainerBoxParentData<RenderBox>;

class RenderRoomyColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  new(this._spacing, {required this._keepsScale});

  /// Rows that are higher than this look empty, as on a tablet.
  static const _most = 1.35;

  double _factor = 1;

  bool _keepsScale;
  bool get keepsScale => _keepsScale;
  set keepsScale(bool value) {
    if (value == _keepsScale) return;
    _keepsScale = value;
    markNeedsLayout();
  }

  double _spacing;
  double get spacing => _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  double get _gaps => _spacing * math.max(0, childCount - 1);

  double _heightOf(double Function(RenderBox child) measure) {
    var height = _gaps;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      height += measure(child);
    }
    return height;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heightOf((child) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _heightOf((child) => child.getMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final loose = BoxConstraints(maxWidth: constraints.maxWidth);
    return constraints.constrain(
      Size(
        constraints.maxWidth,
        _heightOf((child) => child.getDryLayout(loose).height),
      ),
    );
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final loose = BoxConstraints(maxWidth: width);
    if (!_keepsScale) {
      final needed = _heightOf((child) => child.getDryLayout(loose).height);
      _factor = needed == 0
          ? 1
          : (constraints.minHeight / needed).clamp(1.0, _most);
    }
    var y = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (child != firstChild) y += _spacing * _factor;
      child.layout(
        loose.copyWith(minHeight: child.getDryLayout(loose).height * _factor),
        parentUsesSize: true,
      );
      (child.parentData! as _Place).offset = Offset(
        (width - child.size.width) / 2,
        y,
      );
      y += child.size.height;
    }
    // Rounding must not leave a hair to scroll.
    if ((y - constraints.minHeight).abs() < 0.01) y = constraints.minHeight;
    size = constraints.constrain(Size(width, y));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
