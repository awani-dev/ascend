import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/fonts.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reader_bar.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:ascend/features/quran/presentation/readings_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Goes on in the current reading, shows how far it is, and leads to the
/// others.
class ContinueCard extends ConsumerWidget {
  const new({required this.surahs, required this.reading, super.key});

  final List<Surah> surahs;
  final Reading reading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    final at = reading.place;
    final isNew = reading.last == null;
    final progress = ref.watch(readingProgressProvider).value;
    final surah = surahs[at.surah - 1];
    final segments = ref.watch(segmentsProvider).value ?? const [];
    final quarters = ref.watch(quartersProvider).value ?? const [];
    final page = segments.isEmpty ? null : segments.pageOf(at);
    final color = colors.onPrimaryContainer;
    final isArabic = context.readsArabic;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        color: colors.primaryContainer,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => continueReading(context),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ReadingName(reading: reading, color: color),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isNew && at.ayah == 1
                                ? surah.name(context)
                                : placeName(context, format, surahs, at),
                            style: titleStyle(theme.textTheme.headlineSmall)
                                ?.copyWith(color: color),
                          ),
                          if (page != null)
                            Text(
                              pageAndJuz(
                                context,
                                format,
                                quarters,
                                page: page,
                                at: at,
                              ),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: color,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ExcludeSemantics(
                      child: StarBackdrop(
                        size: 96,
                        color: color,
                        child: isArabic
                            // The name is already beside it.
                            ? FittedBox(
                                child: Text(
                                  format.digits(surah.number),
                                  style: titleStyle(
                                    theme.textTheme.headlineMedium,
                                  )?.copyWith(color: color),
                                ),
                              )
                            : ArabicSurahName(
                                surah.nameArabic,
                                size: 32,
                                color: color,
                              ),
                      ),
                    ),
                  ],
                ),
                if (!isNew) ...[
                  const SizedBox(height: 14),
                  _Progress(
                    read: progress?.read.length ?? 0,
                    of: surahs.ayahTotal,
                    color: color,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Which reading goes on, and the way to the others.
class _ReadingName extends StatelessWidget {
  const new({required this.reading, required this.color});

  final Reading reading;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return OverflowBar(
      alignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          reading.last == null ? l10n.startReading : l10n.continueReading,
          style: theme.textTheme.labelLarge?.copyWith(color: color),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: color,
            minimumSize: const Size(48, 48),
            padding: EdgeInsets.zero,
          ),
          onPressed: () => unawaited(showReadingsSheet(context)),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.unfold_more_outlined),
          label: Text(
            reading.nameIn(context),
            semanticsLabel: '${l10n.readings}, ${reading.nameIn(context)}',
          ),
        ),
      ],
    );
  }
}

/// How many verses of the Quran are read.
class _Progress extends ConsumerWidget {
  const new({required this.read, required this.of, required this.color});

  final int read;
  final int of;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final part = read / of;
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: LinearProgressIndicator(
              value: part,
              minHeight: 6 * ref.progressThickness,
              borderRadius: Corners.bar,
              color: color,
              backgroundColor: color.withValues(alpha: 0.22),
            ),
          ),
        ),
        Text(
          ref.formatter(context).percent(part),
          style: theme.textTheme.labelLarge?.copyWith(color: color),
        ),
      ],
    );
  }
}

/// The name of a surah in Arabic. Large text must leave room for the rest.
class ArabicSurahName extends StatelessWidget {
  const new(this.name, {this.size = 24, this.color, super.key});

  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 110),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        name,
        style: TextStyle(fontSize: size * 0.88, color: color),
      ),
    ),
  );
}
