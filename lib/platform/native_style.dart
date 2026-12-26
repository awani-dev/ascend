import 'package:ascend/core/theme.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/day_accent.dart';
import 'package:ascend/platform/surface_palette.dart';
import 'package:ascend_native/ascend_native.dart';
import 'package:flutter/widgets.dart' show Brightness;

/// How notifications, the countdown and the home screen widget look.
NativeStyle nativeStyle(AppSettings settings) {
  final notifications = settings.notifications;
  final widget = settings.widget;
  final appearance = settings.appearance;
  NativePalette palette(AppearanceSettings look, Brightness phone) {
    final colors = SurfacePalette.of(widget.theme, look, phone: phone);
    return NativePalette(
      background: colors.background.toARGB32(),
      text: colors.text.toARGB32(),
      accent: colors.accent.toARGB32(),
      muted: colors.muted.toARGB32(),
    );
  }

  int accent(AppearanceSettings look, Brightness brightness) =>
      notificationAccent(
        notifications.color,
        brightness,
        AscendTheme.accent(look.seedColor, brightness).primary,
      ).toARGB32();
  int? color(AppearanceSettings look) => switch (notifications.color) {
    NotificationColor.amber => 0xFFB86A00,
    NotificationColor.accent => look.seedColor,
    NotificationColor.neutral => null,
  };
  const times = Prayer.values;
  return NativeStyle(
    color: color(appearance),
    dayColors: [
      if (appearance.followsDay && !appearance.dynamicColor)
        for (final (i, time) in times.indexed)
          if (appearance.at(time) case final look)
            NativeDayColors(
              untilPrayerId: times[(i + 1) % times.length].name,
              color: color(look),
              accentLight: accent(look, Brightness.light),
              accentDark: accent(look, Brightness.dark),
              widgetInLight: palette(look, Brightness.light),
              widgetInDark: palette(look, Brightness.dark),
            ),
    ],
    colorFromWallpaper:
        notifications.color == NotificationColor.accent &&
        appearance.dynamicColor,
    usesWallpaper: appearance.dynamicColor,
    showCountdown: notifications.persistent.showCountdown,
    showFasting: notifications.persistent.showFasting,
    showMoon: notifications.persistent.showMoon,
    icon: switch (notifications.icon) {
      NotificationIcon.moon => NativeNotificationIcon.moon,
      NotificationIcon.prayer => NativeNotificationIcon.prayer,
      NotificationIcon.app => NativeNotificationIcon.app,
    },
    accentLight: accent(appearance, Brightness.light),
    accentDark: accent(appearance, Brightness.dark),
    isSouthern: (settings.place?.point.latitude ?? 0) < 0,
    showHijri: notifications.persistent.showHijri,
    showPlace: notifications.persistent.showPlace,
    showSunrise: notifications.persistent.showSunrise,
    widgetTheme: switch (widget.theme) {
      HomeWidgetTheme.system => NativeWidgetTheme.system,
      HomeWidgetTheme.dark => NativeWidgetTheme.dark,
      HomeWidgetTheme.light => NativeWidgetTheme.light,
      HomeWidgetTheme.accent => NativeWidgetTheme.accent,
    },
    widgetInLight: palette(appearance, Brightness.light),
    widgetInDark: palette(appearance, Brightness.dark),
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
