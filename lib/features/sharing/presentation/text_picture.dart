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
    required this.textColor,
    required this.align,
    required this.size,
    required this.basmala,
    required this.arabic,
    required this.arabicStyle,
    required this.latin,
    required this.words,
    required this.wordsStyle,
    required this.source,
    required this.proof,
    super.key,
  });

  final PictureShape shape;
  final Color paper;

  /// The colour of the source, which is small.
  final Color ink;
  final Color textColor;
  final TextAlign align;

  /// The share of the largest size that fits, at most 1.
  final double size;

  /// Stands above the text, on one line.
  final String? basmala;
  final String? arabic;
  final TextStyle arabicStyle;

  /// The sound of [arabic] in Latin letters.
  final String? latin;
  final String? words;

  /// Also of [latin] and of the source, but for the size.
  final TextStyle wordsStyle;
  final String source;

  /// The grade of a hadith and where to read it, or who translated [words].
  final String? proof;

  @override
  Widget build(BuildContext context) {
    final small = wordsStyle.copyWith(color: ink, fontSize: 11, height: 1.4);
    final large = arabicStyle.copyWith(color: textColor);
    final parts = <_Part>[
      if (basmala case final basmala?) (basmala, large, isOneLine: true),
      if (arabic case final arabic?) (arabic, large, isOneLine: false),
      for (final text in [?latin, ?words])
        (text, wordsStyle.copyWith(color: textColor), isOneLine: false),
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
              crossAxisAlignment: .stretch,
              spacing: Space.lg,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, room) =>
                        _Fitted(parts, room.biggest, align: align, size: size),
                  ),
                ),
                Text(
                  source,
                  maxLines: 3,
                  overflow: .ellipsis,
                  textAlign: align,
                  style: small,
                ),
                if (proof case final proof?)
                  Text(proof, textAlign: align, style: small),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

typedef _Part = (String text, TextStyle style, {bool isOneLine});

/// Texts below each other, at [size] of the largest scale that [room] allows.
class _Fitted extends StatelessWidget {
  const new(this.parts, this.room, {required this.align, required this.size});

  static const _gap = 20.0;

  final List<_Part> parts;
  final Size room;
  final TextAlign align;
  final double size;

  static TextDirection _direction(String text) =>
      Bidi.detectRtlDirectionality(text) ? .rtl : .ltr;

  bool _fits(double scale) {
    var hasRoom = true;
    var height = _gap * scale * (parts.length - 1);
    for (final (text, style, :isOneLine) in parts) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: _direction(text),
        textScaler: .linear(scale),
      )..layout(maxWidth: room.width);
      height += painter.height;
      // A word is never broken over two lines.
      final width = isOneLine
          ? painter.maxIntrinsicWidth
          : painter.minIntrinsicWidth;
      hasRoom = hasRoom && width <= room.width;
      painter.dispose();
    }
    return hasRoom && height <= room.height;
  }

  @override
  Widget build(BuildContext context) {
    var scale = 2.0;
    while (scale > 0.02 && !_fits(scale)) {
      scale *= 0.95;
    }
    scale *= size;
    return Column(
      mainAxisAlignment: .center,
      crossAxisAlignment: .stretch,
      spacing: _gap * scale,
      children: [
        for (final (text, style, isOneLine: _) in parts)
          RichText(
            text: TextSpan(text: text, style: style),
            textAlign: align,
            textDirection: _direction(text),
            textScaler: .linear(scale),
          ),
      ],
    );
  }
}
