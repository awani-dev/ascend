import 'package:ascend/core/time.dart';
import 'package:timezone/data/latest_all.dart' as data;
import 'package:timezone/timezone.dart' as tz;

/// [ZoneService] over the bundled IANA database.
final class TzZoneService implements ZoneService {
  new() {
    if (!_loaded) {
      data.initializeTimeZones();
      _loaded = true;
    }
  }

  static bool _loaded = false;

  tz.Location _location(String zoneId) =>
      tz.timeZoneDatabase.locations[zoneId] ?? tz.UTC;

  @override
  bool isKnown(String zoneId) =>
      tz.timeZoneDatabase.locations.containsKey(zoneId);

  @override
  List<String> get zoneIds =>
      tz.timeZoneDatabase.locations.keys.toList()..sort();

  @override
  DateTime wallClock(DateTime instant, String zoneId) {
    final local = tz.TZDateTime.from(instant, _location(zoneId));
    return DateTime.utc(
      local.year,
      local.month,
      local.day,
      local.hour,
      local.minute,
      local.second,
    );
  }

  @override
  DateTime instantAt(CivilDate date, MinuteOfDay minute, String zoneId) {
    final local = tz.TZDateTime(
      _location(zoneId),
      date.year,
      date.month,
      date.day,
      minute.hour,
      minute.minute,
    );
    return DateTime.fromMillisecondsSinceEpoch(
      local.millisecondsSinceEpoch,
      isUtc: true,
    );
  }
}
