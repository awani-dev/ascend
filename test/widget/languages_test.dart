import 'package:ascend/app.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/prayer_times/domain/compass.dart';
import 'package:ascend/features/prayer_times/domain/satellites.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(initializeDateFormatting);

  testWidgets('the Qibla page fits in every language with double text', (
    tester,
  ) async {
    tester.useWindow(const Size(360, 640), textScale: 2);
    const jeddah = GeoPoint(21.54, 39.17);
    SatelliteReading heard(SatelliteAccess access, {int? age}) =>
        SatelliteReading(
          access: access,
          used: 12,
          inView: 31,
          age: Duration(seconds: age ?? 0),
          fix: age == null ? null : (point: jeddah, accuracyMeters: 18),
        );
    final problems = <String>[];
    for (final language in AppLanguage.values) {
      for (final (calibration, satellites) in [
        (Calibration.good, heard(.on, age: 0)),
        (Calibration.poor, heard(.on)),
        (null, heard(.on, age: 50)),
        (null, heard(.notAllowed)),
        (null, heard(.turnedOff)),
        (null, heard(.unavailable)),
      ]) {
        final app = TestApp(
          now: local('Africa/Algiers', 2026, 3, 10, 13),
          settings: AppSettings(
            onboarded: true,
            place: const Place(
              point: jeddah,
              zoneId: 'Asia/Riyadh',
              name: 'Jeddah',
              source: LocationSource.city,
            ),
            display: DisplaySettings(language: language),
          ),
        );
        app.device
          ..heard = satellites
          ..compass = calibration == null
              ? null
              : (
                  degrees: 200,
                  isTrueNorth: true,
                  errorDegrees: null,
                  calibration: calibration,
                  isDisturbed: false,
                );
        await tester.pumpWidget(app.wrap(const AscendApp()));
        await tester.pump(const Duration(milliseconds: 300));
        GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/qibla');
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        final error = tester.takeException();
        if (error != null) {
          problems.add('${language.name}, ${satellites.access.name}: $error');
        }
        await tester.leave(6);
      }
    }
    expect(problems, isEmpty);
  });
}
