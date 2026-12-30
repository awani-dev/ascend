import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/home_tile.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Goes on at the last verse read, or starts at the beginning. While the place
/// is being looked up it already has its size, so nothing below it moves.
class ContinueReadingButton extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final surahs = ref.watch(surahsProvider);
    final readings = ref.watch(readingsProvider);
    if (!surahs.hasValue && surahs.isLoading ||
        !readings.hasValue && readings.isLoading) {
      return const _Shape();
    }
    final list = surahs.value ?? const [];
    final reading = readings.value?.current;
    if (list.isEmpty || reading == null) {
      // Without the list of surahs there is no place to name.
      return _Shape(
        detail: l10n.startReading,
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
      detail: isNew
          ? l10n.startReading
          : readings.requireValue.all.length > 1
          // The end is what a narrow button cuts off.
          ? '$place · ${reading.nameIn(context)}'
          : place,
      onTap: () => continueReading(context),
    );
  }
}

class _Shape extends StatelessWidget {
  const new({this.detail, this.onTap});

  /// Null while it is not known yet.
  final String? detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => HomeTile(
    icon: const DrawnIcon(Glyph.book),
    hue: Hue.green,
    title: context.l10n.navQuran,
    detail: detail,
    onTap: onTap,
  );
}
