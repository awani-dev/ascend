import 'package:ascend/features/zad/domain/hifz.dart';

final class ZadSettings {
  const new({
    this.isShown = true,
    this.withDhikr = false,
    this.minutes = defaultMinutes,
    this.longestGap = ReviewLadder.defaultLongest,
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
  );

  static const minMinutes = 5;
  static const maxMinutes = 60;
  static const defaultMinutes = 10;

  /// Whether Zad has a place in the app. What was done stays stored.
  final bool isShown;

  /// Whether dhikr is one of the steps of a day.
  final bool withDhikr;

  /// Time for memorizing and reviewing each day.
  final int minutes;

  /// Days after which every verse comes back at the latest.
  final int longestGap;

  ReviewLadder get ladder => ReviewLadder(longest: longestGap);

  ZadSettings copyWith({
    bool? isShown,
    bool? withDhikr,
    int? minutes,
    int? longestGap,
  }) => ZadSettings(
    isShown: isShown ?? this.isShown,
    withDhikr: withDhikr ?? this.withDhikr,
    minutes: minutes ?? this.minutes,
    longestGap: longestGap ?? this.longestGap,
  );

  Map<String, Object?> toJson() => {
    'shown': isShown,
    'dhikr': withDhikr,
    'minutes': minutes,
    'longestGap': longestGap,
  };
}
