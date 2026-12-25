import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/presentation/hifz_add_sheet.dart';
import 'package:ascend/features/zad/presentation/hifz_providers.dart';
import 'package:ascend/features/zad/presentation/hifz_surah_sheet.dart';
import 'package:ascend/features/zad/presentation/zad_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// A star for each surah, which fills as the surah is learned. With
/// [showsNames] each stands in a row of its own.
class StarMap extends ConsumerWidget {
  const new({
    required this.surahs,
    required this.hifz,
    required this.showsNames,
    super.key,
  });

  final List<Surah> surahs;
  final Hifz hifz;
  final bool showsNames;

  /// Large enough for a finger.
  static const _cell = 52.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final ladder = ref.watch(settingsProvider.select((s) => s.zad)).ladder;
    final day = ref.watch(zadDayProvider);
    // The numbers grow with the text, as far as some stars still fit in a row.
    final growth = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.8);
    Widget surahAt(int index) {
      final surah = surahs[index];
      final learned = hifz.learnedIn(surah);
      final memory = hifz.memoryOf(surah, ladder, day);
      final known = format.digits(
        l10n.ofVerses('$learned', '${surah.ayahCount}'),
      );
      void open() => unawaited(
        hifz.bySurah.containsKey(surah.number)
            ? showHifzSurah(context, surahs, surah.number)
            : showAddVerses(context, from: (surah: surah.number, ayah: 1)),
      );
      final star = SurahStar(
        memory: memory,
        share: learned / surah.ayahCount,
        text: format.digits(surah.number),
        size: showsNames ? 44 : 44 * growth,
      );
      if (showsNames) {
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: star,
          title: Text(surah.name(context)),
          subtitle: Text('${memory.nameIn(context)} · $known'),
          onTap: open,
        );
      }
      return Semantics(
        button: true,
        label: l10n.surahState(
          surah.name(context),
          memory.nameIn(context),
          known,
        ),
        excludeSemantics: true,
        child: InkResponse(
          radius: _cell * growth / 2,
          onTap: open,
          child: Center(child: star),
        ),
      );
    }

    return showsNames
        ? SliverList.builder(
            itemCount: surahs.length,
            itemBuilder: (_, index) => surahAt(index),
          )
        : SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: _cell * growth + 8,
              mainAxisExtent: _cell * growth,
            ),
            itemCount: surahs.length,
            itemBuilder: (_, index) => surahAt(index),
          );
  }
}

/// What each kind of star means.
class StarLegend extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 8,
    children: [
      for (final memory in SurahMemory.values)
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            SurahStar(memory: memory, share: 0.5, size: 22),
            Flexible(
              child: Text(
                memory.nameIn(context),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
    ],
  );
}

/// The star of a surah. Its shape tells how well the surah is known, so that
/// nobody has to tell colours apart: an outline, a part, a whole star, and a
/// broken outline where something waits for a review.
class SurahStar extends StatelessWidget {
  const new({
    required this.memory,
    required this.share,
    this.text = '',
    this.size = 44,
    super.key,
  });

  final SurahMemory memory;

  /// How much of the surah is learned, from 0 to 1.
  final double share;
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (fill, edge, ink) = switch (memory) {
      SurahMemory.notStarted => (null, colors.outline, colors.onSurfaceVariant),
      SurahMemory.learning || SurahMemory.needsReview => (
        colors.primaryContainer,
        colors.primary,
        colors.onSurface,
      ),
      SurahMemory.firm => (colors.primary, colors.primary, colors.onPrimary),
    };
    return CustomPaint(
      painter: _SurahStarPainter(
        fill: fill,
        edge: edge,
        // One verse of a long surah can be seen as well.
        level: memory == SurahMemory.learning ? 0.2 + 0.7 * share : 1,
        isBroken: memory == SurahMemory.needsReview,
      ),
      child: SizedBox.square(
        dimension: size,
        child: Padding(
          padding: EdgeInsets.all(size / 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              style: theme.textTheme.titleSmall?.copyWith(color: ink),
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahStarPainter extends CustomPainter {
  const new({
    required this.fill,
    required this.edge,
    required this.level,
    required this.isBroken,
  });

  final Color? fill;
  final Color edge;

  /// How high the star is filled, from 0 to 1.
  final double level;
  final bool isBroken;

  @override
  void paint(Canvas canvas, Size size) {
    final star = starPath(size);
    if (fill case final fill?) {
      canvas
        ..save()
        ..clipRect(
          Rect.fromLTRB(0, size.height * (1 - level), size.width, size.height),
        )
        ..drawPath(star, Paint()..color = fill)
        ..restore();
    }
    canvas.drawPath(
      isBroken ? _broken(star) : star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = isBroken ? 2 : 1.4
        ..color = edge,
    );
  }

  /// [star] with a gap in each of its eight corners. The points stay.
  static Path _broken(Path star) {
    final path = Path();
    for (final metric in star.computeMetrics()) {
      final step = metric.length / 8;
      for (var i = 0; i < 8; i++) {
        path
          ..addPath(
            metric.extractPath(i * step, (i + 0.32) * step),
            Offset.zero,
          )
          ..addPath(
            metric.extractPath((i + 0.68) * step, (i + 1) * step),
            Offset.zero,
          );
      }
    }
    return path;
  }

  @override
  bool shouldRepaint(_SurahStarPainter old) =>
      old.fill != fill ||
      old.edge != edge ||
      old.level != level ||
      old.isBroken != isBroken;
}
