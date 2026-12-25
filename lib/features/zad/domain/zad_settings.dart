import 'package:ascend/features/zad/domain/hifz.dart';

final class ZadSettings {
  const new({
    this.minutes = defaultMinutes,
    this.longestGap = ReviewLadder.defaultLongest,
  });

  factory fromJson(Map<String, Object?> json) => ZadSettings(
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

  /// Time for memorizing and reviewing each day.
  final int minutes;

  /// Days after which every verse comes back at the latest.
  final int longestGap;

  ReviewLadder get ladder => ReviewLadder(longest: longestGap);

  ZadSettings copyWith({int? minutes, int? longestGap}) => ZadSettings(
    minutes: minutes ?? this.minutes,
    longestGap: longestGap ?? this.longestGap,
  );

  Map<String, Object?> toJson() => {
    'minutes': minutes,
    'longestGap': longestGap,
  };
}
