import 'package:ascend/core/motion.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Lets [child] glide to its new place when the layout around it changes.
///
/// It compares where it is painted from one frame to the next, so it needs a
/// [RepaintBoundary] around the things that move, or scrolling would count too.
class Glide extends StatefulWidget {
  const new({required this.isOn, required this.child, super.key});

  final bool isOn;
  final Widget child;

  @override
  State<Glide> createState() => _GlideState();
}

class _GlideState extends State<Glide> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller.duration = Motion.of(context, Motion.medium);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _Glide(_controller, isOn: widget.isOn, child: widget.child);
}

class _Glide extends SingleChildRenderObjectWidget {
  const new(this.controller, {required this.isOn, required super.child});

  final AnimationController controller;
  final bool isOn;

  @override
  _RenderGlide createRenderObject(BuildContext context) =>
      _RenderGlide(controller)..isOn = isOn;

  @override
  void updateRenderObject(BuildContext context, _RenderGlide renderObject) =>
      renderObject.isOn = isOn;
}

class _RenderGlide extends RenderProxyBox {
  new(this._controller);

  final AnimationController _controller;
  bool isOn = false;

  Offset? _place;

  /// From the new place back to where the child was.
  Offset _back = Offset.zero;
  bool _hasJustMoved = false;

  Offset get _shift => _hasJustMoved
      ? _back
      : _back * (1 - Motion.curve.transform(_controller.value));

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _controller.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _controller.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_place case final place? when isOn && place != offset) {
      _back = place + _shift - offset;
      _hasJustMoved = true;
      // Nothing may ask for another frame while this one is painted.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _hasJustMoved = false;
        if (attached) _controller.forward(from: 0);
      });
    }
    _place = offset;
    super.paint(context, offset + _shift);
  }
}
