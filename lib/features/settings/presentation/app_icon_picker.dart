import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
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

/// Lets the user choose the app icon. Empty where the system has no choice.
class AppIconPicker extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final current = ref.watch(appIconProvider).value;
    if (current == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SettingsHeading(l10n.appIcon),
        const SizedBox(height: 4),
        Wrap(
          runSpacing: 4,
          children: [
            for (final icon in AppIcon.values)
              Semantics(
                button: true,
                inMutuallyExclusiveGroup: true,
                selected: icon == current,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => unawaited(
                    ref.read(appIconProvider.notifier).choose(icon),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 74),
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
                                color: icon == current
                                    ? colors.primary
                                    : Colors.transparent,
                              ),
                            ),
                            child: AppIconImage(icon, size: 56),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            switch (icon) {
                              AppIcon.graphite => l10n.iconGraphite,
                              AppIcon.cobalt => l10n.iconCobalt,
                              AppIcon.navy => l10n.iconNavy,
                              AppIcon.white => l10n.iconWhite,
                            },
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: icon == current
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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

/// [icon] as the home screen shows it.
class AppIconImage extends StatelessWidget {
  const new(this.icon, {required this.size, super.key});

  final AppIcon icon;
  final double size;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Color(icon.background),
      borderRadius: BorderRadius.circular(size * 0.27),
      // Graphite would vanish on a black page, and white on a white one.
      border: Border.all(
        color: Theme.of(context).colorScheme.outlineVariant,
        strokeAlign: BorderSide.strokeAlignOutside,
      ),
    ),
    child: CustomPaint(size: Size.square(size), painter: _IconPainter(icon)),
  );
}

/// Draws the symbol on the 1024 units of tool/build_icons.ps1.
class _IconPainter extends CustomPainter {
  const new(this.icon);

  final AppIcon icon;

  @override
  void paint(Canvas canvas, Size size) => canvas
    ..scale(size.width / 1024)
    ..drawPath(
      Path()
        ..moveTo(262, 728)
        ..lineTo(512, 292)
        ..lineTo(762, 728),
      Paint()
        ..color = Color(icon.peak)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 116
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    )
    ..drawCircle(const Offset(512, 700), 86, Paint()..color = Color(icon.sun));

  @override
  bool shouldRepaint(_IconPainter old) => old.icon != icon;
}
