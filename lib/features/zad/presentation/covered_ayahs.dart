import 'dart:async';

import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_actions.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/zad/domain/covered_words.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Verses as published, some of whose words cannot be seen. The words keep
/// their place, so nothing moves when they appear.
class CoveredAyahs extends ConsumerStatefulWidget {
  const new({
    required this.ayahs,
    required this.covered,
    this.underlined = const {},
    this.onTap,
    super.key,
  });

  final List<Ayah> ayahs;

  /// Numbers of words, counted through all [ayahs] from 0.
  final Set<int> covered;
  final Set<int> underlined;
  final VoidCallback? onTap;

  @override
  ConsumerState<CoveredAyahs> createState() => _CoveredAyahsState();
}

class _CoveredAyahsState extends ConsumerState<CoveredAyahs>
    with SingleTickerProviderStateMixin {
  final _painter = TextPainter(
    textAlign: TextAlign.center,
    textDirection: TextDirection.rtl,
  );
  final GlobalKey<State<StatefulWidget>> _paint = GlobalKey();

  /// The words that are just appearing.
  Set<int> _appearing = const {};
  late final _appear = AnimationController(vsync: this, value: 1);

  /// Where each word is in the painted text.
  List<WordRange> _words = const [];

  @override
  void didUpdateWidget(CoveredAyahs old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.ayahs, widget.ayahs)) {
      _appearing = const {};
      return;
    }
    final appearing = old.covered.difference(widget.covered);
    if (appearing.isEmpty) return;
    _appearing = appearing;
    _appear.duration = Motion.of(context, Motion.short);
    unawaited(_appear.forward(from: 0).orCancel.catchError((_) {}));
    if (appearing.length == 1) _keepInView(appearing.single);
  }

  @override
  void dispose() {
    _appear.dispose();
    _painter.dispose();
    super.dispose();
  }

  /// A long verse goes on below the edge.
  void _keepInView(int word) =>
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final box = _paint.currentContext?.findRenderObject();
        if (!mounted || box == null || word >= _words.length) return;
        final places = _boxesOf(_painter, _words[word]);
        if (places.isEmpty) return;
        box.showOnScreen(
          rect: places.last.inflate(places.last.height),
          duration: Motion.of(context, Motion.medium),
          curve: Motion.curve,
        );
      });

  /// What a screen reader says. It must not give away what is covered.
  String _spoken(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final parts = <String>[];
    var number = 0;
    for (final ayah in widget.ayahs) {
      final body = ayah.layoutParts.body;
      final words = wordsOf(body);
      final covered = [
        for (var i = 0; i < words.length; i++)
          widget.covered.contains(number + i),
      ];
      if (covered.every((isCovered) => isCovered)) {
        parts.add(format.digits(l10n.coveredVerse('${ayah.ref.ayah}')));
      } else {
        for (final (index, word) in words.indexed) {
          if (!covered[index]) {
            parts.add(body.substring(word.start, word.end));
          } else if (index == 0 || !covered[index - 1]) {
            parts.add('${l10n.coveredWord}.');
          }
        }
      }
      number += words.length;
    }
    return parts.join(' ');
  }

  /// The text with every covered word in a colour that does not show.
  TextSpan _text(TextStyle style, ColorScheme colors) {
    final spans = <InlineSpan>[];
    final painted = <WordRange>[];
    var length = 0;
    void add(String text, [TextStyle? style]) {
      spans.add(TextSpan(text: text, style: style));
      length += text.length;
    }

    for (final ayah in widget.ayahs) {
      final body = ayah.layoutParts.body;
      var at = 0;
      for (final word in wordsOf(body)) {
        if (word.start > at) add(body.substring(at, word.start));
        final number = painted.length;
        final shown = widget.covered.contains(number)
            ? 0.0
            : _appearing.contains(number)
            ? _appear.value
            : 1.0;
        painted.add((start: length, end: length + word.end - word.start));
        add(
          body.substring(word.start, word.end),
          shown == 1
              ? null
              : TextStyle(color: style.color!.withValues(alpha: shown)),
        );
        at = word.end;
      }
      if (at < body.length) add(body.substring(at));
      add(
        ' ${ayahMarker(ayah.ref.ayah)}',
        TextStyle(
          // Other fonts may put the number beside the sign.
          fontFamily: QuranFont.amiriQuran.family,
          color: colors.primary,
        ),
      );
      if (ayah != widget.ayahs.last) add(' ');
    }
    _words = painted;
    return TextSpan(style: style, children: spans);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final size = ref.watch(settingsProvider.select((s) => s.quran.fontSize));
    final style = ref.quranStyle(size, height: 2.1, color: colors.onSurface);
    final scaler = MediaQuery.textScalerOf(context);
    final basmala = widget.ayahs.first.layoutParts.basmala;
    final next = widget.covered.isEmpty
        ? null
        : widget.covered.reduce((a, b) => a < b ? a : b);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTap: widget.onTap,
      child: Semantics(
        label: _spoken(context),
        liveRegion: true,
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (basmala != null)
              Text(
                basmala,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: style.copyWith(color: colors.primary),
              ),
            LayoutBuilder(
              builder: (context, constraints) => AnimatedBuilder(
                animation: _appear,
                builder: (_, _) {
                  _painter
                    ..text = _text(style, colors)
                    ..textScaler = scaler
                    ..layout(
                      minWidth: constraints.maxWidth,
                      maxWidth: constraints.maxWidth,
                    );
                  return CustomPaint(
                    key: _paint,
                    size: Size(constraints.maxWidth, _painter.height),
                    painter: _CoverPainter(
                      text: _painter,
                      covered: [
                        for (final word in widget.covered)
                          if (word != next && word < _words.length)
                            _words[word],
                      ],
                      next: next == null || next >= _words.length
                          ? null
                          : _words[next],
                      underlined: [
                        for (final word in widget.underlined)
                          if (!widget.covered.contains(word) &&
                              word < _words.length)
                            _words[word],
                      ],
                      size: scaler.scale(size),
                      colors: colors,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Where [word] is, with one place for each line it is on.
List<Rect> _boxesOf(TextPainter text, WordRange word) {
  final lines = <Rect>[];
  for (final box in text.getBoxesForSelection(
    TextSelection(baseOffset: word.start, extentOffset: word.end),
  )) {
    final rect = box.toRect();
    if (rect.width <= 0) continue;
    // A letter and its marks may come as several boxes beside each other.
    if (lines.isNotEmpty &&
        (lines.last.center.dy - rect.center.dy).abs() < rect.height / 2) {
      lines.last = lines.last.expandToInclude(rect);
    } else {
      lines.add(rect);
    }
  }
  return lines;
}

class _CoverPainter extends CustomPainter {
  const new({
    required this.text,
    required this.covered,
    required this.next,
    required this.underlined,
    required this.size,
    required this.colors,
  });

  final TextPainter text;
  final List<WordRange> covered;

  /// The word that appears next, with an outline.
  final WordRange? next;
  final List<WordRange> underlined;

  /// Of the letters.
  final double size;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size _) {
    text.paint(canvas, Offset.zero);
    final lines = text.computeLineMetrics();
    // The boxes of a font say little about where its letters are.
    double baselineOf(Rect box) => lines
        .map((line) => line.baseline)
        .reduce(
          (a, b) =>
              (a - box.center.dy).abs() < (b - box.center.dy).abs() ? a : b,
        );
    final cover = Paint()..color = colors.secondaryContainer;
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = colors.primary;
    for (final word in [...covered, ?next]) {
      for (final box in _boxesOf(text, word)) {
        final shape = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(box.center.dx, baselineOf(box) - size * 0.22),
            width: box.width - 2,
            height: size * 1.1,
          ),
          Radius.circular(size / 4),
        );
        canvas.drawRRect(shape, cover);
        if (word == next) canvas.drawRRect(shape, edge);
      }
    }
    for (final word in underlined) {
      for (final box in _boxesOf(text, word)) {
        final y = baselineOf(box) + size * 0.68;
        canvas.drawLine(
          Offset(box.left + 2, y),
          Offset(box.right - 2, y),
          Paint()
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..color = colors.tertiary,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_CoverPainter old) => true;
}
