import 'package:ascend/features/location/data/location_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';

import '../support/fakes.dart';

final class _Phone extends GeolocatorPlatform {
  Position? known;
  int measured = 0;

  static Position at(double latitude, DateTime time) => Position(
    latitude: latitude,
    longitude: 3,
    timestamp: time,
    accuracy: 100,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
  );

  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async => known;

  @override
  Future<Position> getCurrentPosition({
    LocationSettings? locationSettings,
  }) async {
    measured++;
    return at(40, DateTime.now());
  }
}

void main() {
  late _Phone phone;
  final locator = GeolocatorDeviceLocator(zones);
  Future<double> latitude({required bool exact}) async => (await locator.locate(
    exact: exact,
    mayAsk: false,
  )).valueOrNull!.point.latitude;

  setUp(() => GeolocatorPlatform.instance = phone = _Phone());

  test(
    'a rough place comes from a recent position without measuring',
    () async {
      phone.known = _Phone.at(
        36,
        DateTime.now().subtract(const Duration(minutes: 20)),
      );
      expect(await latitude(exact: false), 36);
      expect(phone.measured, 0);
    },
  );

  test('an old position is measured again', () async {
    phone.known = _Phone.at(
      36,
      DateTime.now().subtract(const Duration(hours: 2)),
    );
    expect(await latitude(exact: false), 40);
    phone.known = null;
    expect(await latitude(exact: false), 40);
    expect(phone.measured, 2);
  });

  test('an exact place is always measured', () async {
    phone.known = _Phone.at(36, DateTime.now());
    expect(await latitude(exact: true), 40);
    expect(phone.measured, 1);
  });
}
