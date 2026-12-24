import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/quran/domain/quran.dart' show foldArabic;
import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sqlite3/sqlite3.dart';

final class SqliteCityRepository implements CityRepository {
  const new(this._databases);

  final AssetDatabases _databases;

  @override
  Future<List<Place>> search(String query, {int limit = 40}) async {
    final folded = foldArabic(query);
    if (folded.isEmpty) return const [];
    final db = await _databases.open('cities.db');
    // Names are stored as |name|name, so "|query" matches a prefix.
    final rows = db.select(
      r"SELECT * FROM city WHERE search LIKE ? ESCAPE '\' "
      r"ORDER BY (search LIKE ? ESCAPE '\') DESC, population DESC LIMIT ?",
      [likePattern(folded), likePattern('|$folded'), limit],
    );
    return rows.map(_place).toList();
  }

  @override
  Future<Place?> nearest(GeoPoint point) async {
    final db = await _databases.open('cities.db');
    for (final reach in [0.5, 2.0, 6.0]) {
      final rows = db.select('SELECT * FROM city WHERE lat BETWEEN ? AND ?', [
        point.latitude - reach,
        point.latitude + reach,
      ]);
      Row? best;
      var bestDistance = double.infinity;
      for (final row in rows) {
        final distance = point.metersTo(
          GeoPoint(row['lat'] as double, row['lon'] as double),
        );
        if (distance < bestDistance) {
          bestDistance = distance;
          best = row;
        }
      }
      // Within the band's own half-height the nearest cannot be outside it.
      if (best != null && bestDistance <= reach * 111000) return _place(best);
    }
    return null;
  }

  static Place _place(Row row) => Place(
    point: GeoPoint(row['lat'] as double, row['lon'] as double),
    zoneId: row['zone'] as String,
    name: row['name'] as String,
    arabicName: row['ar'] as String?,
    countryCode: row['country'] as String?,
    source: LocationSource.city,
  );
}

/// Foreground GPS only. Works in airplane mode, though a first fix is slower.
final class GeolocatorDeviceLocator implements DeviceLocator {
  const new(this._zones);

  final ZoneService _zones;

  /// For a rough place, one that the phone found this recently will do. Then
  /// nothing has to be switched on to find it again.
  static const _recent = Duration(minutes: 30);

  @override
  Future<String> deviceZoneId() async {
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      if (_zones.isKnown(zone.identifier)) return zone.identifier;
    } on PlatformException {
      // Falls through to UTC, which the user can correct in settings.
    }
    return 'UTC';
  }

  @override
  Future<bool> askForExact() async {
    final permission = await Geolocator.requestPermission();
    return switch (permission) {
      LocationPermission.whileInUse || LocationPermission.always =>
        await Geolocator.getLocationAccuracy() ==
            LocationAccuracyStatus.precise,
      _ => false,
    };
  }

  @override
  Future<void> openLocationSwitch() => Geolocator.openLocationSettings();

  @override
  Future<Result<LocationFix>> locate({
    required bool exact,
    required bool mayAsk,
  }) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const Err(LocationServiceDisabled());
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && mayAsk) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return Err(
        LocationPermissionDenied(
          permanently: permission == LocationPermission.deniedForever,
        ),
      );
    }
    final known = exact ? null : await Geolocator.getLastKnownPosition();
    if (known != null &&
        DateTime.now().difference(known.timestamp).abs() < _recent) {
      return _fix(known);
    }
    // The Qibla near Makkah needs an exact place. Indoors that can take too
    // long, and then a rough one will do, as the page shows how rough it is.
    for (final (accuracy, seconds) in [
      if (exact) (LocationAccuracy.high, 15),
      (LocationAccuracy.low, 25),
    ]) {
      try {
        return _fix(
          await Geolocator.getCurrentPosition(
            locationSettings: LocationSettings(
              accuracy: accuracy,
              timeLimit: Duration(seconds: seconds),
            ),
          ),
        );
      } on Exception {
        // Tries the next.
      }
    }
    final last = await Geolocator.getLastKnownPosition();
    return last == null ? const Err(LocationUnavailable()) : _fix(last);
  }

  static Result<LocationFix> _fix(Position position) =>
      switch (GeoPoint.tryCreate(position.latitude, position.longitude)) {
        Ok(:final value) => Ok((
          point: value,
          // Zero stands for unknown.
          accuracyMeters: position.accuracy > 0 ? position.accuracy : null,
        )),
        Err(:final failure) => Err(failure),
      };
}
