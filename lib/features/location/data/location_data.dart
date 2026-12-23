import 'dart:math';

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
        final distance = _distanceKm(
          point,
          GeoPoint(row['lat'] as double, row['lon'] as double),
        );
        if (distance < bestDistance) {
          bestDistance = distance;
          best = row;
        }
      }
      // Within the band's own half-height the nearest cannot be outside it.
      if (best != null && bestDistance <= reach * 111) return _place(best);
    }
    return null;
  }

  static double _distanceKm(GeoPoint a, GeoPoint b) {
    double rad(double degrees) => degrees * pi / 180;
    final h =
        pow(sin(rad(b.latitude - a.latitude) / 2), 2) +
        cos(rad(a.latitude)) *
            cos(rad(b.latitude)) *
            pow(sin(rad(b.longitude - a.longitude) / 2), 2);
    return 12742 * asin(min(1, sqrt(h)));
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
  Future<Result<GeoPoint>> locate() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const Err(LocationServiceDisabled());
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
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
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          // City-level accuracy changes prayer times by seconds at most.
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 25),
        ),
      );
      return GeoPoint.tryCreate(position.latitude, position.longitude);
    } on Exception {
      final last = await Geolocator.getLastKnownPosition();
      return last == null
          ? const Err(LocationUnavailable())
          : GeoPoint.tryCreate(last.latitude, last.longitude);
    }
  }
}
