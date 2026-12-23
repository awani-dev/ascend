import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:material_ui/material_ui.dart';

/// Everything that decides how the air looks at one instant. Two equal ones
/// look the same.
typedef Air = ({
  Size size,
  double horizon,
  Sky sky,
  double seconds,
  double hours,
  int seed,
  Offset sun,
  double sunPower,
  Offset moon,
  double moonPower,
  double warmth,
  Offset pole,
  double turn,
  Rect header,
  Rect figure,
});

/// Paints the air with a shader: clouds, light and haze. The picture is small
/// and kept until something changes, so scrolling past it costs nothing.
class SkyAir {
  static const _asset = 'shaders/sky.frag';

  /// Painted pixels for each logical one. Nothing in the air is sharp.
  /// Tests lower it, as they paint without a graphics chip.
  static double detail = 1.5;

  ui.FragmentShader? _shader;
  ui.Image? _picture;
  Air? _painted;

  /// Null-safe before this is done: [paint] then draws the plain colours.
  Future<void> load() async {
    _shader ??= (await ui.FragmentProgram.fromAsset(_asset)).fragmentShader();
  }

  /// Paints again even if nothing changed. The system may drop the picture
  /// while the app is in the background.
  void forget() => _painted = null;

  void dispose() {
    _picture?.dispose();
    _shader?.dispose();
  }

  void paint(Canvas canvas, Air air) {
    final all = Offset.zero & air.size;
    final shader = _shader;
    if (shader == null) {
      canvas.drawRect(
        all,
        Paint()..shader = air.sky.gradient.createShader(all),
      );
      return;
    }
    if (air != _painted) {
      _picture?.dispose();
      _picture = render(shader, air);
      _painted = air;
    }
    final picture = _picture!;
    canvas.drawImageRect(
      picture,
      Offset.zero & Size(picture.width.toDouble(), picture.height.toDouble()),
      all,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  static ui.Image render(ui.FragmentShader shader, Air air) {
    final width = math.max(1, (air.size.width * detail).round());
    final height = math.max(1, (air.size.height * detail).round());
    _set(shader, air);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(
      Offset.zero & Size(width.toDouble(), height.toDouble()),
      Paint()..shader = shader,
    );
    final recorded = recorder.endRecording();
    final image = recorded.toImageSync(width, height);
    recorded.dispose();
    return image;
  }

  /// Sunlight, from white overhead to orange on the horizon.
  static Color light(double warmth) =>
      Color.lerp(const Color(0xFFFFEFC9), const Color(0xFFFF9A52), warmth)!;

  static void _set(ui.FragmentShader shader, Air air) {
    var slot = 0;
    void number(double value) => shader.setFloat(slot++, value);
    void point(Offset value) {
      number(value.dx);
      number(value.dy);
    }

    void box(Rect value) {
      point(value.topLeft);
      point(value.bottomRight);
    }

    void color(Color value) {
      number(value.r);
      number(value.g);
      number(value.b);
    }

    final dark = air.sky.darkness;
    final random = math.Random(air.seed);
    // The order of the uniforms in the shader.
    point(Offset(air.size.width, air.size.height));
    number(detail);
    number(air.horizon);
    number(air.seconds);
    number(air.hours * 0.55);
    point(Offset(random.nextDouble() * 40, random.nextDouble() * 40));
    number(0.25 + 0.6 * random.nextDouble());
    point(air.sun);
    number(air.sunPower);
    point(air.moon);
    number(air.moonPower);
    number(air.warmth);
    number(dark);
    point(air.pole);
    number(-air.turn);
    box(air.header);
    box(air.figure);
    color(air.sky.top);
    color(air.sky.middle);
    color(air.sky.horizon);
    color(light(air.warmth));
    color(cloud(air.sky, air.warmth, air.moonPower));
    color(
      Color.lerp(air.sky.middle, const Color(0xFF7F97B4), 0.32 * (1 - dark))!,
    );
  }

  /// The side of a cloud that faces the light.
  static Color cloud(Sky sky, double warmth, double moonPower) => Color.lerp(
    Color.lerp(const Color(0xFFE3EDF7), const Color(0xFFFFB083), warmth),
    Color.lerp(sky.middle, const Color(0xFF8F9CC8), 0.2 + 0.5 * moonPower),
    sky.darkness,
  )!;
}
