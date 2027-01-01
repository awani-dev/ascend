import 'package:ascend/core/data/tz_zone_service.dart';
import 'package:ascend/features/location/data/location_data.dart';
import 'package:ascend/features/location/domain/arabic_zone_names.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/assets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases();

  group('cities', () {
    test('search in Latin and Arabic script', () async {
      final cities = SqliteCityRepository(assets);
      expect((await cities.search('algiers')).first.countryCode, 'DZ');
      final arabic = await cities.search('مكة');
      expect(arabic.map((c) => c.countryCode), contains('SA'));
      expect(await cities.search('zzzzzz'), isEmpty);
    });

    test('known cities have their Arabic names', () async {
      final cities = SqliteCityRepository(assets);
      for (final (name, country, arabic) in [
        ('Dar Chabanne', 'TN', 'دار شعبان'),
        ('Tunis', 'TN', 'تونس'),
        ('Algiers', 'DZ', 'الجزائر'),
        ('Casablanca', 'MA', 'الدار البيضاء'),
        ('Damascus', 'SY', 'دمشق'),
        ('London', 'GB', 'لندن'),
      ]) {
        final city = (await cities.search(name))
            .firstWhere((c) => c.name == name && c.countryCode == country);
        expect(city.nameFor('ar'), arabic);
        expect(city.nameFor('en'), name);
      }
    });

    test('time zones and methods have Arabic names', () {
      final known = TzZoneService().zoneIds;
      final latin = RegExp('[A-Za-z]');
      for (final MapEntry(key: zone, value: name) in arabicZoneNames.entries) {
        expect(known, contains(zone));
        expect(name, isNot(contains(latin)));
      }
      for (final method in PrayerMethod.values) {
        expect(method.nameFor('ar'), isNot(contains(latin)));
      }
    });

    test('nearest city labels a GPS point, across the date line too', () async {
      final cities = SqliteCityRepository(assets);
      final sydney = await cities.nearest(const GeoPoint(-33.87, 151.21));
      expect(sydney!.zoneId, 'Australia/Sydney');
      final fiji = await cities.nearest(const GeoPoint(-16.8, -179.99));
      expect(fiji?.countryCode, 'FJ');
    });
  });
}
