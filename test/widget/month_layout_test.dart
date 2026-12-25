import 'dart:io';

import 'package:ascend/app.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

/// The month is a table where it fits and a list where it would hide more than
/// a column. The font of the tests is much wider than a real one, so this uses
/// Roboto.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting();
    final sdk = Platform.environment['FLUTTER_ROOT'];
    final roboto = FontLoader('Roboto');
    for (final weight in ['Regular', 'Medium', 'Bold']) {
      final file = File(
        '$sdk/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf',
      );
      roboto.addFont(file.readAsBytes().then(ByteData.sublistView));
    }
    await roboto.load();
  });

  // March 2026 lies in two Hijri months, so its table names the columns twice.
  // The list names them on each of its 31 days.
  for (final (width, scale, names) in [
    (360.0, 1.0, 2),
    (360.0, 1.15, 31),
    (360.0, 2.0, 31),
    (412.0, 1.0, 2),
    (412.0, 1.15, 2),
    (412.0, 1.3, 31),
    (412.0, 2.0, 31),
    (800.0, 2.0, 2),
  ]) {
    testWidgets('the month $width wide with text times $scale', (tester) async {
      tester.view
        ..physicalSize = Size(width, 9000)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      await tester.pumpWidget(app.wrap(const AscendApp()));
      await settle();
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/month');
      await settle();
      expect(find.text('Isha'), findsNWidgets(names));
      expect(find.text('19:40'), findsNWidgets(31));
      if (names == 31) {
        for (final time in find.text('19:40').evaluate()) {
          final box = tester.getRect(find.byWidget(time.widget));
          expect(box.right, lessThanOrEqualTo(width));
        }
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('a long name stands on one line with its time', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 9000)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    for (final use24Hour in [true, false]) {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: .german, use24Hour: use24Hour),
        ),
      );
      Future<void> settle() async {
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      await tester.pumpWidget(app.wrap(const AscendApp()));
      await settle();
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/month');
      await settle();
      final name = tester.getRect(find.text('Sonnenaufgang').first);
      final time = tester.getRect(find.textContaining('6:30').first);
      expect(time.left, greaterThan(name.right - 1));
      expect(time.top, lessThan(name.bottom));
      expect(time.right, lessThanOrEqualTo(360));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
  });
}
