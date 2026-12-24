import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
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

/// When the alarm is wanted at all. Outside of it, the days of its repeat rule
/// pass in silence.
enum AlarmOccasion { always, fasting, ramadan }

extension type const AlarmId(String value) {
  /// The alarm that is only a test. It is never saved.
  static const test = AlarmId('test');
}

final class PrayerAlarm {
  const new({
    required this.id,
    this.anchor = const PrayerAnchor(Prayer.fajr),
    this.direction = AlarmDirection.before,
    this.offset = const Minutes(30),
    this.repeat = const WeeklyRepeat(WeeklyRepeat.allDays),
    this.dayTimes = const {},
    this.occasion = AlarmOccasion.always,
    this.label = '',
    this.enabled = true,
    this.soundId = 'dawn',
    this.vibrate = true,
    this.snooze = const Minutes(9),
    this.maxSnoozes = 3,
    this.challenge = DismissChallenge.none,
    this.armedFor,
  });

  factory fromJson(Map<String, Object?> json) => PrayerAlarm(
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
    // Missing in alarms saved by earlier versions.
    occasion: AlarmOccasion.values.byName(
      json['occasion'] as String? ?? 'always',
    ),
    label: json['label']! as String,
    enabled: json['enabled']! as bool,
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
  final AlarmOccasion occasion;
  final String label;
  final bool enabled;
  final String soundId;
  final bool vibrate;
  final Minutes snooze;
  final int maxSnoozes;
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

  PrayerAlarm copyWith({
    AlarmAnchor? anchor,
    AlarmDirection? direction,
    Minutes? offset,
    AlarmRepeat? repeat,
    Map<int, int>? dayTimes,
    AlarmOccasion? occasion,
    String? label,
    bool? enabled,
    String? soundId,
    bool? vibrate,
    Minutes? snooze,
    int? maxSnoozes,
    DismissChallenge? challenge,
    DateTime? Function()? armedFor,
  }) => PrayerAlarm(
    id: id,
    anchor: anchor ?? this.anchor,
    direction: direction ?? this.direction,
    offset: offset ?? this.offset,
    repeat: repeat ?? this.repeat,
    dayTimes: dayTimes ?? this.dayTimes,
    occasion: occasion ?? this.occasion,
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
    'occasion': occasion.name,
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
  Future<List<PrayerAlarm>> all();
  Future<void> save(PrayerAlarm alarm);
  Future<void> delete(AlarmId id);
}

/// Works out when an alarm rings.
///
/// The repeat rule picks the local dates on which it rings, then each date's
/// time comes from the prayer times around it. Offsets are applied to
/// instants, not wall-clock fields, so a DST change cannot produce a time that
/// does not exist or that happens twice.
final class ComputeAlarmTrigger {
  const new(this._hijriOf, {required this._isFasted});

  final HijriLookup _hijriOf;
  final bool Function(CivilDate date) _isFasted;

  /// How far to look for the next ring of a rare alarm.
  static const searchDays = 400;

  /// Upcoming trigger instants (UTC), soonest first: at most [limit], within
  /// [horizonDays], but always the next one however far away it is.
  List<DateTime> upcoming({
    required PrayerAlarm alarm,
    required PrayerSchedule schedule,
    required DateTime now,
    int horizonDays = 14,
    int limit = 9,
  }) {
    final today = schedule.dateAt(now);
    final horizon = now.add(Duration(days: horizonDays));
    final wanted = alarm.isOneTime ? 1 : limit;
    final triggers = <DateTime>[];
    for (var i = 0; i <= searchDays; i++) {
      final date = today.addDays(i);
      if (triggers.isNotEmpty && i > horizonDays) break;
      if (!alarm.repeat.includes(date, _hijriOf)) continue;
      // Saves calculating the times of a whole year to find Ramadan.
      if (!_suits(alarm.occasion, date) &&
          !_suits(alarm.occasion, date.addDays(1))) {
        continue;
      }
      final rings = {
        for (final at in _ringsOn(date, alarm, schedule))
          if (_suits(alarm.occasion, _dayOf(at, schedule))) at,
      }.toList()..sort();
      for (final at in rings) {
        if (!at.isAfter(now)) continue;
        if (triggers.isNotEmpty && at.isAfter(horizon)) return triggers;
        triggers.add(at);
        if (triggers.length == wanted) return triggers;
      }
    }
    return triggers;
  }

  bool _suits(AlarmOccasion occasion, CivilDate day) => switch (occasion) {
    AlarmOccasion.always => true,
    AlarmOccasion.fasting => _isFasted(day),
    AlarmOccasion.ramadan => _hijriOf(day)?.month == 9,
  };

  /// The day an instant belongs to. The night goes with the day after it, so
  /// that tarawih and suhoor come before the first fast and not after the last.
  /// Iftar still belongs to the day that ends: the change is halfway between
  /// Maghrib and Isha.
  CivilDate _dayOf(DateTime at, PrayerSchedule schedule) {
    final date = schedule.dateAt(at);
    final day = schedule.day(date).valueOrNull;
    if (day == null) return date;
    final maghrib = day[Prayer.maghrib];
    final night = maghrib.add(day[Prayer.isha].difference(maghrib) ~/ 2);
    return at.isBefore(night) ? date : date.addDays(1);
  }

  Iterable<DateTime> _ringsOn(
    CivilDate date,
    PrayerAlarm alarm,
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
    required PrayerAlarm alarm,
    required PrayerSchedule schedule,
    required DateTime now,
  }) => upcoming(
    alarm: alarm,
    schedule: schedule,
    now: now,
    limit: 1,
  ).firstOrNull;
}
