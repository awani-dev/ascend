import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

/// The colours of icons. Each thing keeps its own everywhere, so that it is
/// found by its colour before its name is read. They lean a little towards the
/// colour of the app, as Material asks of colours beside its own.
enum Hue {
  green((0xFF0B7A5B, 0xFFD0F0E2), (0xFF7FDDB8, 0xFF163D30)),
  teal((0xFF00707C, 0xFFCBEFF3), (0xFF7EDBE6, 0xFF0E3B41)),
  blue((0xFF1B63B5, 0xFFD9E7FD), (0xFF9CC5FF, 0xFF18324F)),
  violet((0xFF6A45B8, 0xFFE8DEFD), (0xFFCBB3FF, 0xFF33264F)),
  rose((0xFFB3315B, 0xFFFFDCE5), (0xFFFF9DB8, 0xFF4A1F2D)),
  orange((0xFFB34700, 0xFFFFE0CD), (0xFFFFB488, 0xFF4A2814)),
  amber((0xFFB86A00, 0xFFFFE8BC), (0xFFFFC766, 0xFF453208));

  new(this._light, this._dark);

  final (int, int) _light;
  final (int, int) _dark;

  /// The icon itself, and the soft ground behind it. Whoever chose black and
  /// white for the app gets no other colours.
  ({Color ink, Color ground}) of(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (HSVColor.fromColor(colors.primary).saturation == 0) {
      return (ink: colors.primary, ground: colors.primaryContainer);
    }
    final (ink, ground) = colors.brightness == Brightness.light
        ? _light
        : _dark;
    return (
      ink: Color(ink).harmonizeWith(colors.primary),
      ground: Color(ground).harmonizeWith(colors.primary),
    );
  }
}
