import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:material_ui/material_ui.dart';

/// The symbol of the app icon.
class AppSymbol extends StatelessWidget {
  const new(
    this.shape, {
    required this.size,
    required this.main,
    required this.accent,
    this.margin = 0,
    super.key,
  });

  /// Without the space around it, and coloured like an [Icon].
  factory small(BuildContext context, AppIconShape shape) {
    final theme = IconTheme.of(context);
    return AppSymbol(
      shape,
      size: theme.size!,
      main: theme.color!,
      accent: theme.color!,
      margin: 148,
    );
  }

  final AppIconShape shape;
  final double size;
  final Color main;
  final Color accent;

  /// How much of the canvas to cut off on each side, in its own units.
  final double margin;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _SymbolPainter(this));
}

class _SymbolPainter extends CustomPainter {
  const new(this.symbol);

  final AppSymbol symbol;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / (AppIconShape.size - 2 * symbol.margin))
      ..translate(-symbol.margin, -symbol.margin);
    for (final part in symbol.shape.parts) {
      final paint = Paint()
        ..color = part.isAccent ? symbol.accent : symbol.main;
      if (part.width case final width?) {
        paint
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;
      }
      canvas.drawPath(_outline(part.path), paint);
    }
  }

  static Path _outline(String path) {
    final outline = Path()..fillType = PathFillType.evenOdd;
    for (final step in RegExp('([MLCZ])([^MLCZ]*)').allMatches(path)) {
      final n = [
        for (final number in step[2]!.trim().split(' '))
          if (number.isNotEmpty) double.parse(number),
      ];
      switch (step[1]) {
        case 'M':
          outline.moveTo(n[0], n[1]);
        case 'L':
          outline.lineTo(n[0], n[1]);
        case 'C':
          outline.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
        case 'Z':
          outline.close();
      }
    }
    return outline;
  }

  @override
  bool shouldRepaint(_SymbolPainter old) =>
      old.symbol.shape != symbol.shape ||
      old.symbol.main != symbol.main ||
      old.symbol.accent != symbol.accent ||
      old.symbol.margin != symbol.margin;
}
