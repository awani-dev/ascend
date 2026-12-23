import 'package:ascend/core/theme.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/surfaces.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:material_ui/material_ui.dart';

/// The widget's colours, shared by the real widget and its preview.
final class SurfacePalette {
  const new({
    required this.background,
    required this.text,
    required this.accent,
    required this.muted,
  });

  factory of(
    WidgetTheme theme,
    AppearanceSettings appearance, {
    Color? wallpaper,
  }) {
    ColorScheme scheme(Brightness brightness) => wallpaper == null
        ? AscendTheme.accent(appearance.seedColor, brightness)
        : ColorScheme.fromSeed(seedColor: wallpaper, brightness: brightness);
    switch (theme) {
      case WidgetTheme.dark:
        return SurfacePalette(
          background: const Color(0xFF0B0F0E),
          text: Colors.white,
          accent: scheme(Brightness.dark).primary,
          muted: const Color(0xFFB8C4BF),
        );
      case WidgetTheme.light:
        return SurfacePalette(
          background: const Color(0xFFF8FAF9),
          text: const Color(0xFF141816),
          accent: scheme(Brightness.light).primary,
          muted: const Color(0xFF4A5551),
        );
      case WidgetTheme.accent:
        final dark = scheme(Brightness.dark);
        return SurfacePalette(
          background: dark.primaryContainer,
          text: Colors.white,
          accent: dark.onPrimaryContainer,
          muted: dark.onPrimaryContainer,
        );
    }
  }

  final Color background;
  final Color text;
  final Color accent;
  final Color muted;
}

/// The countdown and highlights of a notification. [accent] is the app's own.
Color notificationAccent(
  NotificationColor color,
  Brightness brightness,
  Color accent,
) => switch ((color, brightness)) {
  (NotificationColor.accent, _) => accent,
  (NotificationColor.amber, Brightness.light) => const Color(0xFF8F4E00),
  (NotificationColor.amber, Brightness.dark) => const Color(0xFFFFC56B),
  (NotificationColor.neutral, Brightness.light) => const Color(0xFF1F1F1F),
  (NotificationColor.neutral, Brightness.dark) => const Color(0xFFF1F1F1),
};
