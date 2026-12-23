import 'dart:async';

import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/ui.dart';
import 'package:ascend/features/moon/domain/moon.dart';
import 'package:ascend/features/prayer_times/presentation/sky.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A day's moon: its name for the whole day, and its light that evening.
typedef MoonOfDay = ({MoonPhase phase, MoonLight light});

final _zoneProvider = Provider.autoDispose<String>(
  (ref) => ref.watch(settingsProvider.select((s) => s.place?.zoneId)) ?? 'UTC',
);

final moonOfDayProvider = Provider.autoDispose.family<MoonOfDay, CivilDate>((
  ref,
  date,
) {
  final zones = ref.watch(servicesProvider).zones;
  final zone = ref.watch(_zoneProvider);
  DateTime at(CivilDate day, int hour) =>
      zones.instantAt(day, MinuteOfDay(hour * 60), zone);
  return (
    phase: Moon.phaseBetween(at(date, 0), at(date.addDays(1), 0)),
    light: Moon.lightAt(at(date, 20)),
  );
});

/// Whether the moon is seen from south of the equator, where it is mirrored.
final isSouthernProvider = Provider.autoDispose<bool>(
  (ref) =>
      ref.watch(settingsProvider.select((s) => s.place?.point.latitude ?? 0)) <
      0,
);

/// Today's Hijri date beside tonight's moon. Opens the moon page.
class MoonDate extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final hijri = ref.watch(hijriTodayProvider);
    final today = ref.watch(todayProvider);
    final moon = ref.watch(moonOfDayProvider(today));
    return Semantics(
      value:
          '${format.moonPhase(moon.phase)}, '
          '${format.percent(moon.light.lit)}',
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => unawaited(context.push('/moon')),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              MoonDisc(
                cycle: moon.light.cycle,
                size: 32,
                isSouthern: ref.watch(isSouthernProvider),
                shade: Sky.night.horizon,
              ),
              Flexible(
                child: Wrap(
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (hijri != null)
                      Text(
                        format.hijri(hijri),
                        style: context
                            .titleFont(theme.textTheme.titleMedium)
                            ?.copyWith(fontSize: 19),
                      ),
                    Text(
                      format.shortDate(today),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The moon tonight or on any day of a Hijri month, and its next phases.
class MoonScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<MoonScreen> createState() => _MoonScreenState();
}

class _MoonScreenState extends ConsumerState<MoonScreen> {
  CivilDate? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final today = ref.watch(todayProvider);
    final selected = _selected ?? today;
    return ScrollPage(
      title: l10n.moon,
      actions: [
        if (selected != today)
          TextButton(
            onPressed: () => setState(() => _selected = null),
            child: Text(l10n.today),
          ),
      ],
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _BigMoon(date: selected),
            const SizedBox(height: 12),
            _MonthOfMoons(
              selected: selected,
              today: today,
              onSelect: (date) => setState(() => _selected = date),
            ),
            const SizedBox(height: 12),
            const _NextPhases(),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: Text(
                l10n.moonHint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BigMoon extends ConsumerWidget {
  const new({required this.date});
  final CivilDate date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final text = Theme.of(context).textTheme;
    final moon = ref.watch(moonOfDayProvider(date));
    final hijri = ref.watch(hijriOfDayProvider(date));
    const sky = Sky.night;
    final white = text.bodyLarge?.copyWith(color: Sky.foreground);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: const StarryPainter(sky),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
          child: Column(
            children: [
              ExcludeSemantics(
                child: MoonDisc(
                  cycle: moon.light.cycle,
                  size: 176,
                  isSouthern: ref.watch(isSouthernProvider),
                  shade: Color.lerp(sky.middle, Sky.foreground, 0.08)!,
                  hasGlow: true,
                ),
              ),
              const SizedBox(height: 28),
              FadeSwitcher(
                child: SizedBox(
                  key: ValueKey(date),
                  width: double.infinity,
                  child: Column(
                    children: [
                      Text(
                        format.moonPhase(moon.phase),
                        textAlign: TextAlign.center,
                        style: context
                            .titleFont(text.headlineMedium)
                            ?.copyWith(color: Sky.foreground),
                      ),
                      Text(
                        context.l10n.moonLit(format.percent(moon.light.lit)),
                        textAlign: TextAlign.center,
                        style: white,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        [
                          if (hijri != null) format.hijri(hijri),
                          format.fullDate(date),
                        ].join('\n'),
                        textAlign: TextAlign.center,
                        style: text.bodyMedium?.copyWith(color: Sky.foreground),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every night of the Hijri month around [selected].
class _MonthOfMoons extends ConsumerWidget {
  const new({
    required this.selected,
    required this.today,
    required this.onSelect,
  });

  final CivilDate selected;
  final CivilDate today;
  final ValueChanged<CivilDate> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hijri = ref.watch(hijriOfDayProvider(selected));
    if (hijri == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSouthern = ref.watch(isSouthernProvider);
    final shade = Sky.night.horizon;
    final first = selected.addDays(1 - hijri.day);
    final nights = [
      for (var i = 0; i < 30; i++)
        if (ref.watch(hijriOfDayProvider(first.addDays(i))) case final night?
            when night.month == hijri.month)
          (date: first.addDays(i), day: night.day),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: l10n.previousMonth,
                  onPressed: () => onSelect(first.addDays(-1)),
                  icon: const Icon(Icons.chevron_left_outlined),
                ),
                Expanded(
                  child: Text(
                    format.hijriMonth(hijri.month),
                    textAlign: TextAlign.center,
                    style: context.titleFont(theme.textTheme.titleLarge),
                  ),
                ),
                IconButton(
                  tooltip: l10n.nextMonth,
                  onPressed: () => onSelect(first.addDays(nights.length)),
                  icon: const Icon(Icons.chevron_right_outlined),
                ),
              ],
            ),
            for (var row = 0; row < nights.length; row += 6)
              Row(
                children: [
                  for (var i = row; i < row + 6; i++)
                    Expanded(
                      child: i >= nights.length
                          ? const SizedBox.shrink()
                          : _Night(
                              label: [
                                format.fullDate(nights[i].date),
                                format.moonPhase(
                                  ref
                                      .watch(moonOfDayProvider(nights[i].date))
                                      .phase,
                                ),
                              ].join(', '),
                              day: format.digits(nights[i].day),
                              isToday: nights[i].date == today,
                              isSelected: nights[i].date == selected,
                              onTap: () => onSelect(nights[i].date),
                              moon: MoonDisc(
                                cycle: ref
                                    .watch(moonOfDayProvider(nights[i].date))
                                    .light
                                    .cycle,
                                size: 26,
                                isSouthern: isSouthern,
                                shade: shade,
                                rim: colors.outlineVariant,
                              ),
                            ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Night extends StatelessWidget {
  const new({
    required this.label,
    required this.day,
    required this.moon,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final String day;
  final Widget moon;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          type: MaterialType.transparency,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: isSelected
                ? BorderSide(color: colors.primary, width: 2)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  moon,
                  const SizedBox(height: 4),
                  Text(
                    day,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isToday ? colors.primary : colors.onSurfaceVariant,
                      fontWeight: isToday ? FontWeight.w800 : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NextPhases extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final theme = Theme.of(context);
    final today = ref.watch(todayProvider);
    final zones = ref.watch(servicesProvider).zones;
    final zone = ref.watch(_zoneProvider);
    // A phase stays listed until the minute it happens.
    ref.watch(nowProvider.select((now) => now.millisecondsSinceEpoch ~/ 60000));
    final moments = Moon.next(ref.read(nowProvider));
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                l10n.nextPhases,
                style: context.titleFont(theme.textTheme.titleLarge),
              ),
            ),
            for (final (:phase, :at) in moments)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                leading: MoonDisc(
                  cycle: phase.index / 8,
                  size: 36,
                  isSouthern: ref.watch(isSouthernProvider),
                  shade: Sky.night.horizon,
                  rim: theme.colorScheme.outlineVariant,
                ),
                title: Text(format.moonPhase(phase)),
                subtitle: Text(
                  [
                    [
                      format.shortDate(zones.dateAt(at, zone)),
                      format.time(at, zone),
                    ].join(', '),
                    format.digits(
                      l10n.inDays(
                        zones.dateAt(at, zone).differenceInDays(today),
                      ),
                    ),
                  ].join('\n'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
