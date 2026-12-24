import 'dart:ui' as ui;

import 'package:ascend/app.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  for (final (theme, direction) in [
    (AppThemeMode.dark, -1),
    (AppThemeMode.light, 1),
  ]) {
    testWidgets('no gap beside a swiped alarm, ${theme.name}', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 700)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          appearance: AppearanceSettings(themeMode: theme),
        ),
      );
      await app.services.alarms.save(const PrayerAlarm(id: AlarmId('one')));
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      final page = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(key: page, child: app.wrap(const AscendApp())),
      );
      await settle();
      GoRouter.of(tester.element(find.byType(NavigationBar))).go('/alarms');
      await settle();

      final swipe = find.byType(Dismissible);
      final area = tester.getRect(swipe);
      final finger = await tester.startGesture(area.center);
      await finger.moveBy(Offset(30.0 * direction, 0));
      await finger.moveBy(Offset(90.0 * direction, 0));
      await tester.pump();

      final red = Theme.of(tester.element(swipe)).colorScheme.errorContainer;
      final surface = Theme.of(tester.element(swipe)).colorScheme.surface;
      final bytes = (await tester.runAsync(() async {
        final boundary =
            page.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        return await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
      }))!;
      // Along the top edge, away from the rounded ends of the whole tile, the
      // card and the red have to meet without the page between them.
      final y = area.top.round() + 1;
      final row = [
        for (var x = area.left.round() + 26; x < area.right - 26; x++)
          Color.fromARGB(
            255,
            bytes.getUint8((y * 360 + x) * 4),
            bytes.getUint8((y * 360 + x) * 4 + 1),
            bytes.getUint8((y * 360 + x) * 4 + 2),
          ),
      ];
      expect(row, contains(red));
      expect(row, isNot(contains(surface)));
      await finger.up();
      await settle();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
