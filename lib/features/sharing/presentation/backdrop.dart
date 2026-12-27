import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/settings/presentation/accent_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// A picture of the user's own behind a text. The veil lies over it so that the
/// words can be read everywhere, and `paper` is where that is hardest.
typedef Backdrop = ({ui.Image image, Color veil, Color paper});

/// Throws an [Exception] if [file] is no picture that the phone can open.
Future<Backdrop> readBackdrop(Uint8List file) async {
  final small = await _decode(
    file,
    (_, _) => const ui.TargetImageSize(width: 32, height: 32),
  );
  final pixels = await small.toByteData();
  small.dispose();
  final (:veil, :paper) = veilFor(Uint8List.sublistView(pixels!));
  final image = await _decode(file, (width, height) {
    // As sharp as the tallest image is drawn, and never too much for memory.
    final scale = [
      1.0,
      1920 / math.min(width, height),
      4096 / math.max(width, height),
    ].reduce(math.min);
    return ui.TargetImageSize(
      width: math.max(1, (width * scale).round()),
      height: math.max(1, (height * scale).round()),
    );
  });
  return (image: image, veil: veil, paper: paper);
}

Future<ui.Image> _decode(
  Uint8List file,
  ui.TargetImageSizeCallback size,
) async {
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(file),
    getTargetSize: size,
  );
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

/// The thinnest veil under which [pixels], four bytes each, can be written on.
/// Light pictures get dark words and all others white ones.
({Color veil, Color paper}) veilFor(Uint8List pixels) {
  final colors = [
    for (var i = 0; i < pixels.length; i += 4)
      Color.fromARGB(255, pixels[i], pixels[i + 1], pixels[i + 2]),
  ];
  final light =
      colors.map((color) => color.computeLuminance()).reduce((a, b) => a + b) /
      colors.length;
  final (ink, ground) = light > 0.4
      ? (Colors.black, Colors.white)
      : (Colors.white, Colors.black);
  // Half of a veil is enough for any picture.
  for (var alpha = 0.0; ; alpha += 0.05) {
    final veil = ground.withValues(alpha: alpha);
    final (paper, contrast) = colors
        .map((color) => Color.alphaBlend(veil, color))
        .map((color) => (color, AscendTheme.contrast(ink, color)))
        .reduce((a, b) => a.$2 <= b.$2 ? a : b);
    // From 4.7 on, the other ink stays below 4.5 and is never taken for it.
    if (contrast >= 4.7) return (veil: veil, paper: paper);
  }
}

/// The picture under its veil.
class BackdropImage extends StatelessWidget {
  const new(this.backdrop, {super.key});
  final Backdrop backdrop;

  @override
  Widget build(BuildContext context) => RawImage(
    image: backdrop.image,
    fit: .cover,
    color: backdrop.veil,
    colorBlendMode: .srcOver,
  );
}

/// The way to a picture of one's own, beside the colours. Shows the one in use.
class BackdropDot extends StatelessWidget {
  const new({required this.backdrop, required this.onTap, super.key});

  final Backdrop? backdrop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: backdrop != null,
      label: context.l10n.ownPicture,
      child: InkResponse(
        radius: 24,
        onTap: onTap,
        child: PickerDot(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: switch (backdrop) {
            null => Icon(
              Icons.add_photo_alternate_outlined,
              size: 18,
              color: colors.onSurface,
            ),
            final backdrop => ClipOval(
              child: Stack(
                fit: .expand,
                children: [
                  BackdropImage(backdrop),
                  Icon(
                    Icons.check_outlined,
                    size: 20,
                    color: AscendTheme.inkOn(backdrop.paper),
                  ),
                ],
              ),
            ),
          },
        ),
      ),
    );
  }
}
