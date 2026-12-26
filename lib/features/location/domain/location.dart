import 'dart:math';

import 'package:ascend/core/angles.dart';
import 'package:ascend/core/result.dart';

final class GeoPoint {
  const new(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  static Result<GeoPoint> tryCreate(double latitude, double longitude) {
    final valid =
        latitude.isFinite &&
        longitude.isFinite &&
        latitude.abs() <= 90 &&
        longitude.abs() <= 180;
    return valid
        ? Ok(GeoPoint(latitude, longitude))
        : const Err(InvalidCoordinates());
  }

  double metersTo(GeoPoint other) {
    final h =
        pow(sin(radians(other.latitude - latitude) / 2), 2) +
        cos(radians(latitude)) *
            cos(radians(other.latitude)) *
            pow(sin(radians(other.longitude - longitude) / 2), 2);
    return 12742000 * asin(min(1, sqrt(h)));
  }

  @override
  bool operator ==(Object other) =>
      other is GeoPoint &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

enum LocationSource { gps, city, manual }

/// A place prayer times can be computed for, together with its IANA zone.
final class Place {
  const new({
    required this.point,
    required this.zoneId,
    required this.name,
    required this.source,
    this.arabicName,
    this.countryCode,
    this.accuracyMeters,
  });

  /// A place that has only its position, named after the nearest [city].
  factory near(
    Place? city, {
    required GeoPoint point,
    required String zoneId,
    required LocationSource source,
    double? accuracyMeters,
  }) => Place(
    point: point,
    zoneId: zoneId,
    name:
        city?.name ??
        '${point.latitude.toStringAsFixed(2)}, '
            '${point.longitude.toStringAsFixed(2)}',
    arabicName: city?.arabicName,
    countryCode: city?.countryCode,
    source: source,
    accuracyMeters: accuracyMeters,
  );

  factory fromJson(Map<String, Object?> json) => Place(
    point: GeoPoint(
      (json['lat']! as num).toDouble(),
      (json['lon']! as num).toDouble(),
    ),
    zoneId: json['zone']! as String,
    name: json['name']! as String,
    arabicName: json['nameAr'] as String?,
    countryCode: json['country'] as String?,
    source: LocationSource.values.byName(json['source']! as String),
    accuracyMeters: (json['accuracy'] as num?)?.toDouble(),
  );

  final GeoPoint point;
  final String zoneId;
  final String name;
  final String? arabicName;
  final String? countryCode;
  final LocationSource source;

  /// How far off [point] may be, as the phone said when it was measured. Null
  /// if it was not measured, or saved before this was kept.
  final double? accuracyMeters;

  Place withArabicName(String? arabicName) => Place(
    point: point,
    zoneId: zoneId,
    name: name,
    arabicName: arabicName,
    countryCode: countryCode,
    source: source,
    accuracyMeters: accuracyMeters,
  );

  String nameFor(String languageCode) =>
      languageCode == 'ar' ? arabicName ?? name : name;

  Map<String, Object?> toJson() => {
    'lat': point.latitude,
    'lon': point.longitude,
    'zone': zoneId,
    'name': name,
    'nameAr': arabicName,
    'country': countryCode,
    'source': source.name,
    if (accuracyMeters != null) 'accuracy': accuracyMeters,
  };

  @override
  bool operator ==(Object other) =>
      other is Place &&
      other.point == point &&
      other.zoneId == zoneId &&
      other.name == name &&
      other.arabicName == arabicName &&
      other.countryCode == countryCode &&
      other.source == source &&
      other.accuracyMeters == accuracyMeters;

  @override
  int get hashCode => Object.hash(
    point,
    zoneId,
    name,
    arabicName,
    countryCode,
    source,
    accuracyMeters,
  );
}

/// Offline city database.
abstract interface class CityRepository {
  Future<List<Place>> search(String query, {int limit = 40});
  Future<Place?> nearest(GeoPoint point);
}

/// A measured position, and how far off it may be if the phone says so.
typedef LocationFix = ({GeoPoint point, double? accuracyMeters});

/// Device positioning. Needs no network.
abstract interface class DeviceLocator {
  /// An [exact] fix takes longer and uses more battery than a rough one.
  /// Only with [mayAsk] does it ask for a permission that is missing.
  Future<Result<LocationFix>> locate({
    required bool exact,
    required bool mayAsk,
  });

  /// Asks for the exact location. False when it is not allowed afterwards.
  Future<bool> askForExact();

  /// Opens the phone's switch for its location.
  Future<void> openLocationSwitch();
  Future<String> deviceZoneId();
}

/// Reads the GPS position and labels it with the nearest known city.
final class PlaceDetector {
  const new(this._locator, this._cities);

  final DeviceLocator _locator;
  final CityRepository _cities;

  Future<Result<Place>> detect({bool exact = true, bool mayAsk = true}) async {
    final located = await _locator.locate(exact: exact, mayAsk: mayAsk);
    switch (located) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: (:final point, :final accuracyMeters)):
        return Ok(
          Place.near(
            await _cities.nearest(point),
            point: point,
            zoneId: await _locator.deviceZoneId(),
            source: LocationSource.gps,
            accuracyMeters: accuracyMeters,
          ),
        );
    }
  }
}
