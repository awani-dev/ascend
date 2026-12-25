import 'package:ascend/core/time.dart';

/// What can be done in a day. One is enough for the day to count. The names
/// are stored.
enum ZadStep { read, review, dhikr }

/// Days on which nothing is expected.
final class ZadPause {
  const new({required this.first, this.last});

  final CivilDate first;

  /// Null until the user goes on.
  final CivilDate? last;

  bool contains(CivilDate day) =>
      first.compareTo(day) <= 0 && (last == null || last!.compareTo(day) >= 0);
}

/// What was done on which day. A day begins at Fajr.
final class ZadDays {
  /// [goalDays] are the days on which the reading goal was reached. They were
  /// kept before Zad was, and begin at midnight. They count until Zad has a
  /// day of reading of its own, or a night could count twice.
  new({
    Map<CivilDate, Set<ZadStep>> steps = const {},
    Set<CivilDate> goalDays = const {},
    this.pauses = const [],
  }) : steps = _withGoalDays(steps, goalDays);

  final Map<CivilDate, Set<ZadStep>> steps;
  final List<ZadPause> pauses;

  static Map<CivilDate, Set<ZadStep>> _withGoalDays(
    Map<CivilDate, Set<ZadStep>> steps,
    Set<CivilDate> goalDays,
  ) {
    final reading = [
      for (final MapEntry(key: day, value: done) in steps.entries)
        if (done.contains(ZadStep.read)) day,
    ]..sort();
    return {
      ...steps,
      for (final day in goalDays)
        if (reading.isEmpty || day.compareTo(reading.first) < 0)
          day: {...?steps[day], ZadStep.read},
    };
  }

  /// One day in this many may be missed without ending the row.
  static const _restEvery = 7;

  Set<ZadStep> on(CivilDate day) => steps[day] ?? const {};

  ZadPause? pauseOn(CivilDate day) =>
      pauses.where((pause) => pause.contains(day)).firstOrNull;

  bool isPaused(CivilDate day) => pauseOn(day) != null;

  /// Whether [day] is the first one after a pause.
  bool isBack(CivilDate day) =>
      !isPaused(day) && pauses.any((pause) => pause.last == day.addDays(-1));

  /// Days in a row up to [day]. A day still open breaks nothing. Rest days and
  /// paused days are passed over, and add nothing.
  int streak(CivilDate day) {
    if (steps.isEmpty) return 0;
    final first = steps.keys.reduce((a, b) => a.compareTo(b) < 0 ? a : b);
    var at = steps.containsKey(day) ? day : day.addDays(-1);
    var length = 0;
    var sinceRest = _restEvery - 1;
    while (at.compareTo(first) >= 0) {
      if (steps.containsKey(at)) {
        length++;
        sinceRest++;
      } else if (!isPaused(at)) {
        if (sinceRest < _restEvery - 1) break;
        sinceRest = 0;
      }
      at = at.addDays(-1);
    }
    return length;
  }
}
