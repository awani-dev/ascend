import 'dart:typed_data';

import 'package:ascend/core/theme.dart';
import 'package:ascend/features/sharing/presentation/backdrop.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Uint8List pixels(List<Color> colors) => Uint8List.fromList([
    for (final color in colors)
      for (final part in [color.r, color.g, color.b, 1]) (part * 255).round(),
  ]);

  test('words can be read on every part of any picture', () {
    const night = Color(0xFF101830);
    const snow = Color(0xFFF4F8FF);
    for (final (colors, ink) in [
      ([night, night], Colors.white),
      ([snow, snow], Colors.black),
      // A moon in the night, and a bird before the snow.
      ([night, night, night, Colors.white], Colors.white),
      ([snow, snow, snow, Colors.black], Colors.black),
      ([const Color(0xFF808080)], Colors.white),
      (Colors.primaries, Colors.white),
    ]) {
      final (:veil, :paper) = veilFor(pixels(colors));
      expect(AscendTheme.inkOn(paper), ink);
      for (final color in colors) {
        expect(
          AscendTheme.contrast(ink, Color.alphaBlend(veil, color)),
          greaterThanOrEqualTo(4.5),
        );
      }
      // The picture is still to be seen.
      expect(veil.a, lessThan(0.6));
    }
    // One that is dark already stays as it is.
    expect(veilFor(pixels([night])).veil.a, 0);
  });
}
