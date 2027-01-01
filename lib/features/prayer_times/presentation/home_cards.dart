import 'dart:async';

import 'package:ascend/core/hues.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// A message with one button, where the next prayer would be.
class HomeMessage extends StatelessWidget {
  const new({
    required this.icon,
    required this.hue,
    required this.title,
    required this.button,
    required this.onPressed,
    this.detail,
    super.key,
  });

  final IconData icon;
  final Hue hue;
  final String title;
  final String? detail;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: hue.of(context).ink),
            const SizedBox(height: Space.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: titleStyle(text.headlineSmall),
            ),
            if (detail != null) ...[
              const SizedBox(height: Space.md),
              Text(detail!, textAlign: TextAlign.center, style: text.bodyLarge),
            ],
            const SizedBox(height: Space.xl),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
              onPressed: onPressed,
              child: Text(button),
            ),
          ],
        ),
      ),
    );
  }
}

/// Before there is a city: why it is needed and how to choose it.
class NoLocationMessage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => HomeMessage(
    icon: Icons.add_location_alt_outlined,
    hue: Hue.rose,
    title: context.l10n.locationNeeded,
    detail: context.l10n.locationReason,
    button: context.l10n.chooseLocation,
    onPressed: () => unawaited(context.push('/location')),
  );
}

/// On polar days without a sunrise or sunset. Another rule for high latitudes
/// is offered only where it could help: the automatic one already finds the
/// most days.
class NoTimesMessage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final canHelp = switch (ref.watch(
      settingsProvider.select((s) => s.calculation.highLatitude),
    )) {
      HighLatitudeMode.middleOfNight || HighLatitudeMode.twilightAngle => true,
      HighLatitudeMode.automatic || HighLatitudeMode.seventhOfNight => false,
    };
    return HomeMessage(
      icon: Icons.schedule_outlined,
      hue: Hue.teal,
      title: l10n.timesUnavailable,
      detail: canHelp ? l10n.highLatitudeHint : null,
      button: canHelp ? l10n.openCalculation : l10n.chooseLocation,
      onPressed: () => unawaited(
        context.push(canHelp ? '/section/calculation' : '/location'),
      ),
    );
  }
}
