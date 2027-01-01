import 'dart:math' as math;

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The day from Fajr to Isha as a line: thick where voluntary prayers are
/// allowed and thin where not, with a mark at [now]. The rows below the card
/// say the same in words.
class ForbiddenBar extends ConsumerWidget {
  const new({required this.day, required this.now, super.key});

  final PrayerDay day;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final start = day[Prayer.fajr];
    final length = day[Prayer.isha].difference(start).inSeconds;
    double share(DateTime at) => at.difference(start).inSeconds / length;
    return ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.xs,
        children: [
          CustomPaint(
            size: const Size.fromHeight(28),
            painter: _BarPainter(
              forbidden: [
                for (final window in day.forbidden)
                  (share(window.start), share(window.end)),
              ],
              now: share(now),
              color: colors.primary,
              trackColor: colors.onPrimaryContainer.withValues(alpha: 0.35),
              isRightToLeft: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final prayer in [Prayer.fajr, Prayer.isha])
                Text(
                  format.prayer(prayer),
                  style: text.labelMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  const new({
    required this.forbidden,
    required this.now,
    required this.color,
    required this.trackColor,
    required this.isRightToLeft,
  });

  /// From and to, as shares of the line.
  final List<(double, double)> forbidden;
  final double now;
  final Color color;
  final Color trackColor;
  final bool isRightToLeft;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final middle = size.height / 2;
    final mark = now >= 0 && now <= 1 ? now * size.width : null;
    void line(double from, double to, double height, Color color) {
      // Room around the mark and between two parts, as in Material's slider.
      for (final (start, end) in [
        if (mark == null || mark < from - 6 || mark > to + 6)
          (from + 1, to - 1)
        else ...[
          (from + 1, mark - 6),
          (mark + 6, to - 1),
        ],
      ]) {
        if (end - start < 8) continue;
        canvas.drawRRect(
          RRect.fromLTRBR(
            start,
            middle - height / 2,
            end,
            middle + height / 2,
            Radius.circular(math.min(height, end - start) / 2),
          ),
          Paint()..color = color,
        );
      }
    }

    // Those without a gap between them, such as after Asr and at sunset, are
    // one part.
    final parts = <(double, double)>[];
    for (final (start, end) in forbidden) {
      if (parts.lastOrNull case (final from, final to) when start <= to) {
        parts.last = (from, math.max(to, end));
      } else {
        parts.add((start, end));
      }
    }
    var at = 0.0;
    for (final (start, end) in [...parts, (1.0, 1.0)]) {
      line(at * size.width, start * size.width, 14, color);
      line(start * size.width, end * size.width, 4, trackColor);
      at = end;
    }
    if (mark != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(mark, middle),
            width: 4,
            height: size.height,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) => old != this;
}
