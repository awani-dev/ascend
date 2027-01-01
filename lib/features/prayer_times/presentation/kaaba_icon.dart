import 'package:material_ui/material_ui.dart';

const kaabaGold = Color(0xFFE0B252);

/// The Kaaba as an icon, always upright.
void paintKaabaIcon(
  Canvas canvas,
  Offset center, {
  required Color edge,
  double side = 40,
}) {
  final cube = Rect.fromCenter(center: center, width: side, height: side);
  final shape = RRect.fromRectAndRadius(cube, Radius.circular(side * 0.175));
  canvas
    ..drawRRect(shape, Paint()..color = const Color(0xFF17181A))
    ..drawRect(
      Rect.fromLTWH(cube.left, cube.top + side * 0.25, side, side * 0.15),
      Paint()..color = kaabaGold,
    )
    ..drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side < 20 ? 1 : 1.5
        ..color = edge.withValues(alpha: 0.8),
    );
}
