import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/features/settings/presentation/app_symbol.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The icon in use, which the system remembers. Null where it has no choice.
final appIconProvider = AsyncNotifierProvider<AppIconController, AppIcon?>(
  AppIconController.new,
);

class AppIconController extends AsyncNotifier<AppIcon?> {
  @override
  Future<AppIcon?> build() => ref.watch(servicesProvider).device.appIcon();

  Future<void> choose(AppIcon icon) async {
    final device = ref.read(servicesProvider).device;
    try {
      await device.setAppIcon(icon);
    } on PlatformException {
      // The picker goes on showing the icon the system kept.
    }
    state = AsyncData(await device.appIcon());
  }
}

/// Lets the user choose the shape and the colour of the app icon. Empty where
/// the system has no choice.
class AppIconPicker extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final current = ref.watch(appIconProvider).value;
    if (current == null) return const SizedBox.shrink();
    void choose(AppIcon icon) {
      if (icon == current) return;
      unawaited(ref.read(appIconProvider.notifier).choose(icon));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsHeading(l10n.appIcon),
        const SizedBox(height: 4),
        Wrap(
          runSpacing: 4,
          children: [
            for (final shape in AppIconShape.values)
              _ShapeChoice(
                icon: AppIcon(shape, current.color),
                label: switch (shape) {
                  AppIconShape.dome => l10n.iconDome,
                  AppIconShape.crescent => l10n.iconCrescent,
                  AppIconShape.gateway => l10n.iconGateway,
                  AppIconShape.star => l10n.iconStar,
                },
                isChosen: shape == current.shape,
                onTap: () => choose(AppIcon(shape, current.color)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          children: [
            for (final color in AppIconColor.values)
              _ColorChoice(
                color: color,
                label: switch (color) {
                  AppIconColor.graphite => l10n.iconGraphite,
                  AppIconColor.black => l10n.iconBlack,
                  AppIconColor.cobalt => l10n.iconCobalt,
                  AppIconColor.navy => l10n.iconNavy,
                  AppIconColor.emerald => l10n.iconEmerald,
                  AppIconColor.white => l10n.iconWhite,
                },
                isChosen: color == current.color,
                onTap: () => choose(AppIcon(current.shape, color)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          l10n.appIconHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ShapeChoice extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.isChosen,
    required this.onTap,
  });

  final AppIcon icon;
  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: isChosen,
      child: InkWell(
        borderRadius: Corners.field,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 72),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(21),
                    border: Border.all(
                      width: 2.5,
                      color: isChosen ? colors.primary : Colors.transparent,
                    ),
                  ),
                  child: AppIconImage(icon, size: 52),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isChosen ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorChoice extends StatelessWidget {
  const new({
    required this.color,
    required this.label,
    required this.isChosen,
    required this.onTap,
  });

  final AppIconColor color;
  final String label;
  final bool isChosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    inMutuallyExclusiveGroup: true,
    selected: isChosen,
    child: Tooltip(
      message: label,
      child: InkResponse(
        radius: 24,
        onTap: onTap,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(color.background),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
              child: isChosen
                  ? Icon(
                      Icons.check_outlined,
                      size: 22,
                      color: Color(color.main),
                    )
                  : null,
            ),
          ),
        ),
      ),
    ),
  );
}

/// [icon] as the home screen shows it.
class AppIconImage extends StatelessWidget {
  const new(this.icon, {required this.size, super.key});

  final AppIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Color(icon.color.background),
      borderRadius: BorderRadius.circular(size * 0.27),
      // Graphite would vanish on a black page, and white on a white one.
      border: Border.all(
        color: Theme.of(context).colorScheme.outlineVariant,
        strokeAlign: BorderSide.strokeAlignOutside,
      ),
    ),
    child: AppSymbol(
      icon.shape,
      size: size,
      main: Color(icon.color.main),
      accent: Color(icon.color.accent),
    ),
  );
}
