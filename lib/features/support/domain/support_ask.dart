import 'package:ascend/core/time.dart';

/// When home may ask for a contribution: on a day on which something was
/// finished, the 7th of them and then every 60th, and never again once the user
/// has answered.
final class SupportAsk {
  const new({this.days = 0, this.last, this.isAnswered = false});

  factory fromJson(Map<String, Object?> json) => SupportAsk(
    days: json['days'] as int? ?? 0,
    last: switch (json['last']) {
      final String day => CivilDate.parse(day),
      _ => null,
    },
    isAnswered: json['answered'] as bool? ?? false,
  );

  static const _first = 7;
  static const _pause = 60;

  /// Days on which athkar, a round, the reading goal or a review was finished.
  final int days;

  /// The last of them.
  final CivilDate? last;

  /// Whatever the answer was.
  final bool isAnswered;

  SupportAsk finishedOn(CivilDate day) =>
      isAnswered || day == last ? this : SupportAsk(days: days + 1, last: day);

  bool isDue(CivilDate today) =>
      !isAnswered &&
      today == last &&
      days >= _first &&
      (days - _first) % _pause == 0;

  Map<String, Object?> toJson() => {
    'days': days,
    'last': last?.toString(),
    'answered': isAnswered,
  };
}
