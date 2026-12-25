import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:ascend/features/settings/presentation/slider_tile.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// How long to memorize each day, and how far apart reviews may be.
class HifzSettings extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final zad = ref.watch(settingsProvider.select((s) => s.zad));
    void set(ZadSettings value) => ref.change((s) => s.copyWith(zad: value));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SliderTile(
          label: l10n.timePerDay,
          hint: l10n.timePerDayHint,
          value: zad.minutes.toDouble(),
          format: (v) => format.minutes(v.round()),
          min: ZadSettings.minMinutes.toDouble(),
          max: ZadSettings.maxMinutes.toDouble(),
          step: 5,
          defaultValue: ZadSettings.defaultMinutes.toDouble(),
          onChanged: (v) => set(zad.copyWith(minutes: v.round())),
        ),
        const SizedBox(height: 8),
        Text(
          format.digits(l10n.reviewEvery(zad.longestGap)),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final days in ReviewLadder.longestChoices)
              ChoiceChip(
                label: Text(format.digits(l10n.days(days))),
                selected: days == zad.longestGap,
                onSelected: (_) => set(zad.copyWith(longestGap: days)),
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
