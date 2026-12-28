/// The small icon of every notification.
enum NotificationIcon {
  /// Tonight's phase.
  moon,

  /// The sun or moon of the next prayer.
  prayer,

  /// The symbol of the app icon.
  app,
}

/// The accent of a notification: its icon, countdown and highlights.
enum NotificationColor { amber, accent, neutral }

/// What reminders show and how they behave. Everything but the two details
/// is Android only: iOS decides the rest itself.
final class ReminderLook {
  const new({
    this.countdown = true,
    this.showHijri = false,
    this.showPlace = false,
    this.popUp = true,
    this.onLockScreen = true,
    this.minutes = 0,
  });

  factory fromJson(Map<String, Object?> json) => ReminderLook(
    countdown: json['countdown']! as bool,
    showHijri: json['hijri']! as bool,
    showPlace: json['place']! as bool,
    popUp: json['popUp']! as bool,
    onLockScreen: json['lockScreen']! as bool,
    minutes: (json['minutes']! as int).clamp(0, maxMinutes),
  );

  static const maxMinutes = 120;

  /// The time left, live, on reminders in advance.
  final bool countdown;
  final bool showHijri;
  final bool showPlace;

  /// Whether reminders appear over other apps.
  final bool popUp;
  final bool onLockScreen;

  /// How long a reminder stays. 0 keeps it until it is dismissed.
  final int minutes;

  ReminderLook copyWith({
    bool? countdown,
    bool? showHijri,
    bool? showPlace,
    bool? popUp,
    bool? onLockScreen,
    int? minutes,
  }) => ReminderLook(
    countdown: countdown ?? this.countdown,
    showHijri: showHijri ?? this.showHijri,
    showPlace: showPlace ?? this.showPlace,
    popUp: popUp ?? this.popUp,
    onLockScreen: onLockScreen ?? this.onLockScreen,
    minutes: minutes ?? this.minutes,
  );

  Map<String, Object?> toJson() => {
    'countdown': countdown,
    'hijri': showHijri,
    'place': showPlace,
    'popUp': popUp,
    'lockScreen': onLockScreen,
    'minutes': minutes,
  };
}
