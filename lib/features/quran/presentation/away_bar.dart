import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/domain/reading.dart';
import 'package:ascend/features/quran/presentation/quran_providers.dart';
import 'package:ascend/features/quran/presentation/reading_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Says where the current reading stopped while the verses on screen, from
/// [first] to [last], are too far from there to count. One tap goes back.
/// Otherwise shows [child].
class AwayBar extends ConsumerWidget {
  const new({
    required this.order,
    required this.first,
    required this.last,
    required this.onReturn,
    this.child = const SizedBox(width: double.infinity),
    super.key,
  });

  final VerseOrder order;
  final AyahRef first;
  final AyahRef last;
  final ValueChanged<AyahRef> onReturn;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reading = ref.watch(readingsProvider).value?.current;
    final isAway = reading != null && order.isAway(reading, first, last);
    return FadeSwitcher(
      child: isAway
          ? _ReturnBar(order: order, place: reading.place, onReturn: onReturn)
          : child,
    );
  }
}

class _ReturnBar extends ConsumerWidget {
  const new({required this.order, required this.place, required this.onReturn});

  final VerseOrder order;
  final AyahRef place;
  final ValueChanged<AyahRef> onReturn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = ref.formatter(context);
    return Material(
      color: colors.secondaryContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 6, 8, 6),
          child: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(
                  context.l10n.yourPlace(
                    placeName(context, format, order.surahs, place),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: colors.onSecondaryContainer,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => onReturn(place),
                child: Text(context.l10n.returnToVerse),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
