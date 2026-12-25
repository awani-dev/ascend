import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/zad/domain/hifz.dart';

final class ZadSettings {
  const new({
    this.isShown = true,
    this.withDhikr = false,
    this.minutes = defaultMinutes,
    this.longestGap = ReviewLadder.defaultLongest,
    this.isOnHome = true,
    this.reminder,
  });

  factory fromJson(Map<String, Object?> json) => ZadSettings(
    isShown: json['shown'] as bool? ?? true,
    withDhikr: json['dhikr'] as bool? ?? false,
    minutes: (json['minutes'] as int? ?? defaultMinutes).clamp(
      minMinutes,
      maxMinutes,
    ),
    longestGap: switch (json['longestGap']) {
      final int days when ReviewLadder.longestChoices.contains(days) => days,
      _ => ReviewLadder.defaultLongest,
    },
    isOnHome: json['home'] as bool? ?? true,
    reminder: switch (json['reminder']) {
      final String id => AlarmAnchor.parse(id),
      _ => null,
    },
  );

  static const minMinutes = 5;
  static const maxMinutes = 60;
  static const defaultMinutes = 10;

  /// A reminder waits until the prayer has been prayed.
  static const afterPrayer = Minutes(30);

  /// Whether Zad has a place in the app. What was done stays stored.
  final bool isShown;

  /// Whether dhikr is one of the steps of a day.
  final bool withDhikr;

  /// Time for memorizing and reviewing each day.
  final int minutes;

  /// Days after which every verse comes back at the latest.
  final int longestGap;

  /// Whether what is due has a row on the home page.
  final bool isOnHome;

  /// The prayer or the time on the clock that a reminder follows, once a day
  /// at most. Null for none.
  final AlarmAnchor? reminder;

  ReviewLadder get ladder => ReviewLadder(longest: longestGap);

  ZadSettings copyWith({
    bool? isShown,
    bool? withDhikr,
    int? minutes,
    int? longestGap,
    bool? isOnHome,
    AlarmAnchor? Function()? reminder,
  }) => ZadSettings(
    isShown: isShown ?? this.isShown,
    withDhikr: withDhikr ?? this.withDhikr,
    minutes: minutes ?? this.minutes,
    longestGap: longestGap ?? this.longestGap,
    isOnHome: isOnHome ?? this.isOnHome,
    reminder: reminder == null ? this.reminder : reminder(),
  );

  Map<String, Object?> toJson() => {
    'shown': isShown,
    'dhikr': withDhikr,
    'minutes': minutes,
    'longestGap': longestGap,
    'home': isOnHome,
    'reminder': reminder?.id,
  };
}
