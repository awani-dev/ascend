import 'package:ascend/core/tokens.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart';

/// The shapes of an image, as wide as each other.
enum PictureShape {
  square(360),
  portrait(450),
  story(640);

  new(this.height);

  static const width = 360.0;

  /// Pixels for each unit: 1080 across, what the usual apps show.
  static const sharpness = 3.0;

  final double height;
}

/// A text on a plain ground, with its source at the foot. It looks the same
/// whatever size of text the phone uses, because others will see it.
class TextPicture extends StatelessWidget {
  const new({
    required this.shape,
    required this.paper,
    required this.ink,
    required this.arabic,
    required this.arabicStyle,
    required this.words,
    required this.source,
    required this.proof,
    super.key,
  });

  final PictureShape shape;
  final Color paper;
  final Color ink;
  final String? arabic;
  final TextStyle arabicStyle;
  final String? words;
  final String source;

  /// The grade of a hadith and where to read it.
  final String? proof;

  @override
  Widget build(BuildContext context) {
    final font = Theme.of(context).textTheme.bodyLarge!;
    final small = font.copyWith(color: ink, fontSize: 11, height: 1.4);
    final parts = [
      if (arabic case final arabic?) (arabic, arabicStyle.copyWith(color: ink)),
      if (words case final words?)
        (words, font.copyWith(color: ink, fontSize: 17, height: 1.5)),
    ];
    return MediaQuery.withNoTextScaling(
      child: ColoredBox(
        color: paper,
        child: SizedBox(
          width: PictureShape.width,
          height: shape.height,
          child: Padding(
            padding: const EdgeInsets.all(Space.xxl),
            child: Column(
              spacing: Space.lg,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, room) => _Fitted(parts, room.biggest),
                  ),
                ),
                Text(
                  source,
                  maxLines: 3,
                  overflow: .ellipsis,
                  textAlign: .center,
                  style: small,
                ),
                if (proof case final proof?)
                  Text(proof, textAlign: .center, style: small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Texts below each other, as large as [room] allows.
class _Fitted extends StatelessWidget {
  const new(this.parts, this.room);

  static const _gap = 20.0;

  final List<(String, TextStyle)> parts;
  final Size room;

  static TextDirection _direction(String text) =>
      Bidi.detectRtlDirectionality(text) ? .rtl : .ltr;

  double _heightAt(double scale) {
    var height = _gap * scale * (parts.length - 1);
    for (final (text, style) in parts) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: _direction(text),
        textScaler: .linear(scale),
      )..layout(maxWidth: room.width);
      height += painter.height;
      painter.dispose();
    }
    return height;
  }

  @override
  Widget build(BuildContext context) {
    var scale = 1.4;
    while (scale > 0.02 && _heightAt(scale) > room.height) {
      scale *= 0.95;
    }
    return Column(
      mainAxisAlignment: .center,
      spacing: _gap * scale,
      children: [
        for (final (text, style) in parts)
          RichText(
            text: TextSpan(text: text, style: style),
            textAlign: .center,
            textDirection: _direction(text),
            textScaler: .linear(scale),
          ),
      ],
    );
  }
}
