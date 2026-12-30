import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// The sky, and the cards of home below it. The cards come first: the sky has
/// the room they leave, so on most phones nothing is out of view. A [Column]
/// cannot do this in a page that scrolls when there is too little room.
class SkyOverCards extends MultiChildRenderObjectWidget {
  new({
    required this.window,
    required this.leastSky,
    required this.mostSky,
    required Widget sky,
    required Widget cards,
    super.key,
  }) : super(children: [sky, cards]);

  /// The height in view.
  final double window;

  /// What the height of the sky stays between.
  final double leastSky;
  final double mostSky;

  @override
  RenderSkyOverCards createRenderObject(BuildContext context) =>
      RenderSkyOverCards(window, leastSky, mostSky);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSkyOverCards renderObject,
  ) => renderObject.update(window, leastSky, mostSky);
}

class _Place extends ContainerBoxParentData<RenderBox>;

class RenderSkyOverCards extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  new(this._window, this._least, this._most);

  double _window;
  double _least;
  double _most;

  void update(double window, double least, double most) {
    if (window == _window && least == _least && most == _most) return;
    _window = window;
    _least = least;
    _most = most;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final cards = lastChild!
      ..layout(BoxConstraints.tightFor(width: width), parentUsesSize: true);
    final sky = (_window - cards.size.height).clamp(_least, _most);
    firstChild!.layout(BoxConstraints.tightFor(width: width, height: sky));
    (cards.parentData! as _Place).offset = Offset(0, sky);
    size = Size(width, math.max(_window, sky + cards.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
