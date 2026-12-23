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
  });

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
  );

  final GeoPoint point;
  final String zoneId;
  final String name;
  final String? arabicName;
  final String? countryCode;
  final LocationSource source;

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
  };

  @override
  bool operator ==(Object other) =>
      other is Place &&
      other.point == point &&
      other.zoneId == zoneId &&
      other.name == name &&
      other.arabicName == arabicName &&
      other.countryCode == countryCode &&
      other.source == source;

  @override
  int get hashCode =>
      Object.hash(point, zoneId, name, arabicName, countryCode, source);
}

/// Offline city database.
abstract interface class CityRepository {
  Future<List<Place>> search(String query, {int limit = 40});
  Future<Place?> nearest(GeoPoint point);
}

/// Device positioning. Needs no network.
abstract interface class DeviceLocator {
  Future<Result<GeoPoint>> locate();
  Future<String> deviceZoneId();
}

/// Reads the GPS position and labels it with the nearest known city.
final class DetectPlace {
  const new(this._locator, this._cities);

  final DeviceLocator _locator;
  final CityRepository _cities;

  Future<Result<Place>> call() async {
    final located = await _locator.locate();
    switch (located) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        final city = await _cities.nearest(value);
        final coordinates =
            '${value.latitude.toStringAsFixed(2)}, '
            '${value.longitude.toStringAsFixed(2)}';
        return Ok(
          Place(
            point: value,
            zoneId: await _locator.deviceZoneId(),
            name: city?.name ?? coordinates,
            arabicName: city?.arabicName,
            countryCode: city?.countryCode,
            source: LocationSource.gps,
          ),
        );
    }
  }
}
