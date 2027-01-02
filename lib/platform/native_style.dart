import 'package:ascend/core/theme.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/domain/reminder_look.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/platform/surface_palette.dart';
import 'package:ascend_native/ascend_native.dart';
import 'package:flutter/widgets.dart' show Brightness;

/// How notifications, the countdown and the home screen widget look.
NativeStyle nativeStyle(AppSettings settings) {
  final notifications = settings.notifications;
  final widget = settings.widget;
  final appearance = settings.appearance;
  NativePalette palette(Brightness phone) {
    final colors = SurfacePalette.of(widget.theme, appearance, phone: phone);
    return NativePalette(
      background: colors.background.toARGB32(),
      text: colors.text.toARGB32(),
      accent: colors.accent.toARGB32(),
      muted: colors.muted.toARGB32(),
      onAccent: colors.onAccent.toARGB32(),
      container: colors.container.toARGB32(),
      onContainer: colors.onContainer.toARGB32(),
    );
  }

  NativeWidgetStyle style(HomeWidgetStyle style) => switch (style) {
    HomeWidgetStyle.tiles => NativeWidgetStyle.tiles,
    HomeWidgetStyle.shape => NativeWidgetStyle.shape,
  };

  int accent(Brightness brightness) => notificationAccent(
    notifications.color,
    brightness,
    AscendTheme.accent(appearance.seedColor, brightness).primary,
  ).toARGB32();
  return NativeStyle(
    color: switch (notifications.color) {
      NotificationColor.amber => 0xFFB86A00,
      NotificationColor.accent => appearance.seedColor,
      NotificationColor.neutral => null,
    },
    colorFromWallpaper:
        notifications.color == NotificationColor.accent &&
        appearance.dynamicColor,
    usesWallpaper: appearance.dynamicColor,
    showCountdown: notifications.persistent.showCountdown,
    showMoon: notifications.persistent.showMoon,
    icon: switch (notifications.icon) {
      NotificationIcon.moon => NativeNotificationIcon.moon,
      NotificationIcon.prayer => NativeNotificationIcon.prayer,
      NotificationIcon.app => NativeNotificationIcon.app,
    },
    accentLight: accent(Brightness.light),
    accentDark: accent(Brightness.dark),
    isSouthern: (settings.place?.point.latitude ?? 0) < 0,
    showHijri: notifications.persistent.showHijri,
    showPlace: notifications.persistent.showPlace,
    showSunrise: notifications.persistent.showSunrise,
    widgetNextStyle: style(widget.nextStyle),
    widgetDayStyle: style(widget.dayStyle),
    widgetTheme: switch (widget.theme) {
      HomeWidgetTheme.system => NativeWidgetTheme.system,
      HomeWidgetTheme.dark => NativeWidgetTheme.dark,
      HomeWidgetTheme.light => NativeWidgetTheme.light,
      HomeWidgetTheme.accent => NativeWidgetTheme.accent,
    },
    widgetInLight: palette(Brightness.light),
    widgetInDark: palette(Brightness.dark),
    widgetOpacity: widget.opacity,
    widgetTextSize: widget.textSize,
    widgetShowCountdown: widget.showCountdown,
    widgetShowHijri: widget.showHijri,
    widgetShowPlace: widget.showPlace,
    widgetShowPrayers: widget.showPrayers,
    reminderCountdown: notifications.look.countdown,
    reminderPopUp: notifications.look.popUp,
    reminderOnLockScreen: notifications.look.onLockScreen,
    reminderMinutes: notifications.look.minutes,
  );
}
