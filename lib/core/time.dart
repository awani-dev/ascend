/// Time primitives shared by every feature. Pure Dart.
library;

/// Source of the current instant. Injected so tests are deterministic.
abstract interface class Clock {
  DateTime nowUtc();
}

final class SystemClock implements Clock {
  const new();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

/// A calendar date with no time or zone attached.
final class CivilDate implements Comparable<CivilDate> {
  factory(int year, int month, int day) =>
      CivilDate._(DateTime.utc(year, month, day));

  const new _(this._utc);

  /// The date that [time] shows in its own zone.
  factory of(DateTime time) => CivilDate(time.year, time.month, time.day);

  /// Parses `yyyy-MM-dd`.
  factory parse(String iso) {
    final [y, m, d] = iso.split('-').map(int.parse).toList();
    return CivilDate(y, m, d);
  }

  final DateTime _utc;

  int get year => _utc.year;
  int get month => _utc.month;
  int get day => _utc.day;

  /// 1 = Monday … 7 = Sunday, matching [DateTime.weekday].
  int get weekday => _utc.weekday;

  /// Midnight UTC on this date; use only for date arithmetic or formatting.
  DateTime get asUtcMidnight => _utc;

  /// Midnight in the zone of the phone, as the date pickers want it.
  DateTime get asLocalMidnight => DateTime(year, month, day);

  CivilDate addDays(int days) =>
      CivilDate(_utc.year, _utc.month, _utc.day + days);

  int differenceInDays(CivilDate other) => _utc.difference(other._utc).inDays;

  @override
  int compareTo(CivilDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) => other is CivilDate && other._utc == _utc;

  @override
  int get hashCode => _utc.hashCode;

  @override
  String toString() =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}

/// A whole number of minutes, so offsets never mix with hours or seconds.
extension type const Minutes(int value) {
  Duration get duration => Duration(minutes: value);
}

extension StartedMinutes on Duration {
  /// Started minutes count, so time that is left never becomes 0 too early.
  int get startedMinutes => (inSeconds / 60).ceil();
}

/// Minutes since local midnight.
extension type const MinuteOfDay(int value) {
  /// What a clock shows at [clock].
  new of(DateTime clock) : value = clock.hour * 60 + clock.minute;

  int get hour => value ~/ 60;
  int get minute => value % 60;
}

/// Converts between instants and wall-clock time in an IANA zone.
abstract interface class ZoneService {
  bool isKnown(String zoneId);

  /// Wall-clock fields for [instant], carried in a UTC [DateTime].
  DateTime wallClock(DateTime instant, String zoneId);

  /// The instant at which [zoneId] clocks show [date] at [minute].
  DateTime instantAt(CivilDate date, MinuteOfDay minute, String zoneId);

  List<String> get zoneIds;
}

extension ZoneServiceDates on ZoneService {
  CivilDate dateAt(DateTime instant, String zoneId) {
    final wall = wallClock(instant, zoneId);
    return CivilDate.of(wall);
  }
}
