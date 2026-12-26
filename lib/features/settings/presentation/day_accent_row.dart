import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/day_moment.dart';
import 'package:ascend/features/settings/domain/day_accent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The accents of the day in their order, with a ring around the one of now.
class DayAccentRow extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(
      prayerPositionProvider.select((p) => p?.current?.prayer),
    );
    final ring = Theme.of(context).colorScheme.onSurface;
    // The switch above says it in words.
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          spacing: 6,
          children: [
            for (final prayer in Prayer.values)
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 48),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: AnimatedContainer(
                      duration: Motion.of(context, Motion.medium),
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          width: 2,
                          color: prayer == now ? ring : Colors.transparent,
                        ),
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(dayAccents[prayer]!),
                        ),
                        child: IconTheme.merge(
                          data: const IconThemeData(
                            color: Colors.white,
                            size: 20,
                          ),
                          child: Center(child: DayMoment.ofPrayer(prayer).icon),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
