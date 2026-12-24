import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Goes on at the last verse read, or starts at the beginning. While the place
/// is being looked up it already has its size, so nothing below it moves.
class ContinueReadingButton extends ConsumerWidget {
  const new({this.isMain = true, super.key});

  /// Whether this is the main button of the page. Otherwise it is quieter.
  final bool isMain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final surahs = ref.watch(surahsProvider);
    final readings = ref.watch(readingsProvider);
    if (!surahs.hasValue && surahs.isLoading ||
        !readings.hasValue && readings.isLoading) {
      return Semantics(
        label: l10n.navQuran,
        child: const _Shape(isMain: false),
      );
    }
    final list = surahs.value ?? const [];
    final reading = readings.value?.current;
    if (list.isEmpty || reading == null) {
      // Without the list of surahs there is no place to name.
      return _Shape(
        isMain: isMain,
        title: l10n.startReading,
        detail: l10n.navQuran,
        onTap: () => context.go('/quran'),
      );
    }
    final isNew = reading.last == null;
    final place = placeName(
      context,
      ref.formatter(context),
      list,
      reading.place,
    );
    return _Shape(
      isMain: isMain,
      title: isNew ? l10n.startReading : l10n.continueReading,
      detail: readings.requireValue.all.length > 1
          ? '${reading.nameIn(context)} · $place'
          : isNew && reading.place.ayah == 1
          ? list[reading.place.surah - 1].name(context)
          : place,
      onTap: () => continueReading(context),
    );
  }
}

class _Shape extends StatelessWidget {
  const new({required this.isMain, this.title, this.detail, this.onTap});

  final bool isMain;

  /// Null while it is not known yet.
  final String? title;
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = isMain ? colors.onPrimary : colors.onSurface;
    return Card(
      color: isMain ? colors.primary : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              spacing: 16,
              children: [
                IconTheme.merge(
                  data: IconThemeData(size: 26, color: color),
                  child: const DrawnIcon(Glyph.book),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: title == null ? 6 : 0,
                    children: [
                      _Line(
                        title,
                        style: theme.textTheme.titleMedium,
                        color: color,
                        emptyWidth: 136,
                      ),
                      _Line(
                        detail,
                        style: theme.textTheme.bodyMedium,
                        color: color,
                        emptyWidth: 96,
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_outlined, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A line of text, or a bar in its place while there is none.
class _Line extends StatelessWidget {
  const new(
    this.text, {
    required this.style,
    required this.color,
    required this.emptyWidth,
  });

  final String? text;
  final TextStyle? style;
  final Color color;
  final double emptyWidth;

  @override
  Widget build(BuildContext context) => switch (text) {
    final text? => Text(text, style: style?.copyWith(color: color)),
    null => Container(
      width: emptyWidth,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      // As high as the words that will be there.
      child: Text(' ', style: style?.copyWith(height: 1)),
    ),
  };
}
