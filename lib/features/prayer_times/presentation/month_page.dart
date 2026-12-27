import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:ascend/features/prayer_times/domain/calendar_files.dart';
import 'package:material_ui/material_ui.dart';

/// One day on a printed page: the cells of its row.
typedef PageRow = ({List<String> cells, bool isFriday});

/// A month of prayer times to print, on one A4 page. It is drawn rather than
/// built from widgets, because no screen ever shows it.
final class MonthPage {
  const new({
    required this.title,
    required this.lines,
    required this.names,
    required this.rows,
    required this.font,
    required this.direction,
  });

  final String title;

  /// Below the title: the other calendar, the place and the method.
  final List<String> lines;

  /// Above the columns: the weekday, both dates, then the times.
  final List<String> names;
  final List<PageRow> rows;
  final TextStyle font;
  final TextDirection direction;

  /// A4 in points, and the dots for each point: 200 to an inch.
  static const _size = Size(595, 842);
  static const _dots = 200 / 72;
  static final int width = (_size.width * _dots).round();
  static final int height = (_size.height * _dots).round();

  static const _margin = 40.0;
  static const _black = Color(0xFF000000);
  static const _grey = Color(0xFF555555);

  /// What part of the width each of the first columns has. The times share
  /// the rest.
  static const _dates = [0.08, 0.07, 0.17];

  /// The page as a PDF takes it.
  Future<List<int>> pack() async {
    final recorder = ui.PictureRecorder();
    paint(Canvas(recorder)..scale(_dots));
    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    picture.dispose();
    final data = await image.toByteData();
    image.dispose();
    return packedPage(data!);
  }

  void paint(Canvas canvas) {
    canvas.drawRect(
      Offset.zero & _size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    const page = Rect.fromLTRB(_margin, _margin, 595 - _margin, 842 - _margin);
    var top = page.top;
    void line(String text, double size, {bool isBold = false}) {
      final height = size * 1.5;
      _text(
        canvas,
        text,
        Rect.fromLTWH(page.left, top, page.width, height),
        size,
        isBold: isBold,
        color: isBold ? _black : _grey,
      );
      top += height;
    }

    line(title, 22, isBold: true);
    for (final text in lines) {
      line(text, 11);
    }
    top += 10;

    // A month of 31 days fills the page. Shorter ones keep the same rows.
    final height = (page.bottom - top) / (math.max(rows.length, 31) + 1);
    final times = names.length - _dates.length;
    final rest = (1 - _dates.reduce((a, b) => a + b)) / times;
    void row(List<String> cells, {required bool isBold}) {
      var start = 0.0;
      for (final (i, cell) in cells.indexed) {
        final width = page.width * (i < _dates.length ? _dates[i] : rest);
        final left = direction == TextDirection.ltr
            ? page.left + start
            : page.right - start - width;
        _text(
          canvas,
          cell,
          Rect.fromLTWH(left + 2, top, width - 4, height),
          10,
          isBold: isBold,
        );
        start += width;
      }
      top += height;
    }

    row(names, isBold: true);
    canvas.drawLine(
      Offset(page.left, top),
      Offset(page.right, top),
      Paint()..color = _black,
    );
    for (final (i, day) in rows.indexed) {
      if (i.isOdd) {
        canvas.drawRect(
          Rect.fromLTWH(page.left, top, page.width, height),
          Paint()..color = const Color(0xFFF0F0F0),
        );
      }
      row(day.cells, isBold: day.isFriday);
    }
  }

  /// In the middle of [box], and smaller where it would not fit.
  void _text(
    Canvas canvas,
    String text,
    Rect box,
    double size, {
    bool isBold = false,
    Color color = _black,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: font.copyWith(
          color: color,
          fontSize: size,
          fontWeight: isBold ? .w700 : .w400,
          height: 1.2,
          letterSpacing: 0,
        ),
      ),
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final scale = math.min(1, box.width / painter.width).toDouble();
    if (scale < 1) {
      painter
        ..textScaler = .linear(scale * 0.99)
        ..layout();
    }
    painter.paint(
      canvas,
      box.center - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }
}
