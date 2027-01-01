import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';

/// The moment an alarm is measured from.
sealed class AlarmAnchor {
  const new();

  factory parse(String id) => switch (id) {
    'midnight' => const MidnightAnchor(),
    'lastThird' => const LastThirdAnchor(),
    'duha' => const DuhaAnchor(),
    _ when id.startsWith(ClockAnchor.prefix) => ClockAnchor(
      MinuteOfDay(
        int.parse(id.substring(ClockAnchor.prefix.length)).clamp(0, 1439),
      ),
    ),
    _ => PrayerAnchor(Prayer.values.byName(id)),
  };

  /// Every anchor that follows the sun, in the order of the day.
  static final List<AlarmAnchor> all = List.unmodifiable([
    const PrayerAnchor(Prayer.fajr),
    const PrayerAnchor(Prayer.sunrise),
    const DuhaAnchor(),
    const PrayerAnchor(Prayer.dhuhr),
    const PrayerAnchor(Prayer.asr),
    const PrayerAnchor(Prayer.maghrib),
    const PrayerAnchor(Prayer.isha),
    const MidnightAnchor(),
    const LastThirdAnchor(),
  ]);

  String get id;

  /// Null when [day] has no such moment.
  DateTime? instantOn(PrayerDay day);

  @override
  bool operator ==(Object other) => other is AlarmAnchor && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

final class PrayerAnchor extends AlarmAnchor {
  const new(this.prayer);
  final Prayer prayer;

  @override
  String get id => prayer.name;

  @override
  DateTime instantOn(PrayerDay day) => day[prayer];
}

final class MidnightAnchor extends AlarmAnchor {
  const new();

  @override
  String get id => 'midnight';

  @override
  DateTime instantOn(PrayerDay day) => day.midnight;
}

final class LastThirdAnchor extends AlarmAnchor {
  const new();

  @override
  String get id => 'lastThird';

  @override
  DateTime instantOn(PrayerDay day) => day.lastThird;
}

final class DuhaAnchor extends AlarmAnchor {
  const new();

  @override
  String get id => 'duha';

  @override
  DateTime? instantOn(PrayerDay day) => day.duha?.start;
}

/// A fixed time on the clock, like an ordinary alarm.
final class ClockAnchor extends AlarmAnchor {
  const new(this.minute);
  final MinuteOfDay minute;

  static const prefix = 'clock:';

  @override
  String get id => '$prefix${minute.value}';

  /// The clock belongs to the place, not to the prayer day.
  @override
  DateTime? instantOn(PrayerDay day) => null;
}

enum AlarmDirection {
  before(-1),
  after(1);

  new(this.sign);
  final int sign;
}

enum DismissChallenge { none, shake, math }

extension type const AlarmId(String value) {
  /// The alarm that is only a test. It is never saved.
  static const test = AlarmId('test');
}

final class Alarm {
  const new({
    required this.id,
    this.anchor = const PrayerAnchor(Prayer.fajr),
    this.direction = AlarmDirection.before,
    this.offset = const Minutes(30),
    this.repeat = const WeeklyRepeat(WeeklyRepeat.allDays),
    this.dayTimes = const {},
    this.label = '',
    this.enabled = true,
    this.soundId = 'dawn',
    this.vibrate = true,
    this.snooze = const Minutes(9),
    this.maxSnoozes = defaultSnoozes,
    this.challenge = DismissChallenge.none,
    this.armedFor,
  });

  factory fromJson(Map<String, Object?> json) => Alarm(
    id: AlarmId(json['id']! as String),
    anchor: AlarmAnchor.parse(json['anchor']! as String),
    direction: AlarmDirection.values.byName(json['direction']! as String),
    offset: Minutes((json['offset']! as int).clamp(0, maxOffset)),
    repeat: switch (json['repeat']) {
      final Map<String, Object?> repeat => AlarmRepeat.fromJson(repeat),
      // Alarms saved by earlier versions had weekdays only.
      _ => switch ({...(json['weekdays']! as List<Object?>).cast<int>()}) {
        final days when days.isEmpty => const OnceRepeat(),
        final days => WeeklyRepeat(days),
      },
    },
    dayTimes: {
      for (final MapEntry(:key, :value)
          in ((json['dayTimes'] ?? const <String, Object?>{})
                  as Map<String, Object?>)
              .entries)
        int.parse(key): value! as int,
    },
    label: json['label']! as String,
    // For a day, alarms could be limited to fasting days or Ramadan. Those must
    // not begin to ring every day.
    enabled:
        json['enabled']! as bool && (json['occasion'] ?? 'always') == 'always',
    soundId: json['sound']! as String,
    vibrate: json['vibrate']! as bool,
    snooze: Minutes((json['snooze']! as int).clamp(1, 60)),
    maxSnoozes: (json['maxSnoozes']! as int).clamp(0, 20),
    challenge: DismissChallenge.values.byName(json['challenge']! as String),
    armedFor: switch (json['armedFor']) {
      final int ms => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
      _ => null,
    },
  );

  static const maxOffset = 720;

  final AlarmId id;
  final AlarmAnchor anchor;
  final AlarmDirection direction;
  final Minutes offset;

  final AlarmRepeat repeat;

  /// Weekdays with a time of their own, measured like [baseTime].
  final Map<int, int> dayTimes;
  final String label;
  final bool enabled;
  final String soundId;
  final bool vibrate;
  final Minutes snooze;
  final int maxSnoozes;

  static const defaultSnoozes = 3;
  final DismissChallenge challenge;

  /// For a one-time alarm, the instant it was set to ring.
  final DateTime? armedFor;

  bool get isOneTime => repeat is OnceRepeat;

  /// Minutes from the anchor, negative before it. For a clock alarm, the
  /// minute of the day.
  int get baseTime => switch (anchor) {
    ClockAnchor(:final minute) => minute.value,
    _ => offset.value * direction.sign,
  };

  int timeOn(int weekday) => dayTimes[weekday] ?? baseTime;

  Alarm copyWith({
    AlarmAnchor? anchor,
    AlarmDirection? direction,
    Minutes? offset,
    AlarmRepeat? repeat,
    Map<int, int>? dayTimes,
    String? label,
    bool? enabled,
    String? soundId,
    bool? vibrate,
    Minutes? snooze,
    int? maxSnoozes,
    DismissChallenge? challenge,
    DateTime? Function()? armedFor,
  }) => Alarm(
    id: id,
    anchor: anchor ?? this.anchor,
    direction: direction ?? this.direction,
    offset: offset ?? this.offset,
    repeat: repeat ?? this.repeat,
    dayTimes: dayTimes ?? this.dayTimes,
    label: label ?? this.label,
    enabled: enabled ?? this.enabled,
    soundId: soundId ?? this.soundId,
    vibrate: vibrate ?? this.vibrate,
    snooze: snooze ?? this.snooze,
    maxSnoozes: maxSnoozes ?? this.maxSnoozes,
    challenge: challenge ?? this.challenge,
    armedFor: armedFor == null ? this.armedFor : armedFor(),
  );

  Map<String, Object?> toJson() => {
    'id': id.value,
    'anchor': anchor.id,
    'direction': direction.name,
    'offset': offset.value,
    'repeat': repeat.toJson(),
    'dayTimes': {
      for (final MapEntry(:key, :value) in dayTimes.entries) '$key': value,
    },
    'label': label,
    'enabled': enabled,
    'sound': soundId,
    'vibrate': vibrate,
    'snooze': snooze.value,
    'maxSnoozes': maxSnoozes,
    'challenge': challenge.name,
    'armedFor': armedFor?.millisecondsSinceEpoch,
  };
}

abstract interface class AlarmRepository {
  /// Every alarm that can be read. The others are kept, see [damaged].
  Future<List<Alarm>> all();

  /// Saved alarms that cannot be read, and so do not ring.
  Future<List<AlarmId>> damaged();
  Future<void> save(Alarm alarm);

  /// Saves [alarm] in place of [old], unless that was changed or deleted since
  /// it was read. For planning, which can run while the user edits alarms.
  Future<void> replace(Alarm old, Alarm alarm);
  Future<void> delete(AlarmId id);
}

/// Works out when an alarm rings.
///
/// The repeat rule picks the local dates on which it rings, then each date's
/// time comes from the prayer times around it. Offsets are applied to
/// instants, not wall-clock fields, so a DST change cannot produce a time that
/// does not exist or that happens twice.
final class AlarmTriggerCalculator {
  const new(this._hijriOf);

  final HijriLookup _hijriOf;

  /// Upcoming trigger instants (UTC), soonest first: at most [limit], within
  /// [horizonDays], but always the next one however far away it is.
  List<DateTime> upcoming({
    required Alarm alarm,
    required PrayerSchedule schedule,
    required DateTime now,
    int horizonDays = 14,
    int limit = 9,
  }) {
    final today = schedule.dateAt(now);
    final horizon = now.add(Duration(days: horizonDays));
    final wanted = alarm.isOneTime ? 1 : limit;
    final triggers = <DateTime>[];
    for (var i = 0; i <= alarm.repeat.searchDays; i++) {
      final date = today.addDays(i);
      if (triggers.isNotEmpty && i > horizonDays) break;
      if (!alarm.repeat.includes(date, _hijriOf)) continue;
      final rings = _ringsOn(date, alarm, schedule).toSet().toList()..sort();
      for (final at in rings) {
        if (!at.isAfter(now)) continue;
        if (triggers.isNotEmpty && at.isAfter(horizon)) return triggers;
        triggers.add(at);
        if (triggers.length == wanted) return triggers;
      }
    }
    return triggers;
  }

  Iterable<DateTime> _ringsOn(
    CivilDate date,
    Alarm alarm,
    PrayerSchedule schedule,
  ) sync* {
    final time = alarm.timeOn(date.weekday);
    if (alarm.anchor is ClockAnchor) {
      yield schedule.instantAt(date, MinuteOfDay(time));
      return;
    }
    // A late anchor plus a long offset can ring up to two days after its own.
    for (final day in schedule.days(date.addDays(-2), 4)) {
      final at = alarm.anchor.instantOn(day)?.add(Duration(minutes: time));
      if (at != null && schedule.dateAt(at) == date) yield at;
    }
  }

  DateTime? next({
    required Alarm alarm,
    required PrayerSchedule schedule,
    required DateTime now,
  }) => upcoming(
    alarm: alarm,
    schedule: schedule,
    now: now,
    limit: 1,
  ).firstOrNull;
}
