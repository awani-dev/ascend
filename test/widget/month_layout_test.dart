import 'dart:io';

import 'package:ascend/app.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// The month is a table where it fits and a list where it would hide more than
/// a column. The font of the tests is much wider than a real one, so this uses
/// the one of the app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await initializeDateFormatting();
    final inter = File('assets/fonts/Inter-Variable.ttf').readAsBytes();
    await (FontLoader(
      'Inter',
    )..addFont(inter.then(ByteData.sublistView))).load();
  });

  // Ramadan 1447 lies in two Gregorian months, so its table names the columns
  // twice. The list names them on each of its 30 days.
  for (final (width, scale, names) in [
    (360.0, 1.0, 2),
    (360.0, 1.15, 30),
    (360.0, 2.0, 30),
    (412.0, 1.0, 2),
    (412.0, 1.15, 2),
    (412.0, 1.3, 2),
    (412.0, 1.5, 30),
    (412.0, 2.0, 30),
    (800.0, 2.0, 2),
  ]) {
    testWidgets('the month $width wide with text times $scale', (tester) async {
      final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));

      await tester.open(
        app,
        '/month',
        size: Size(width, 9000),
        textScale: scale,
      );
      expect(find.text('Isha'), findsNWidgets(names));
      expect(find.text('19:40'), findsNWidgets(30));
      if (names == 30) {
        for (final time in find.text('19:40').evaluate()) {
          final box = tester.getRect(find.byWidget(time.widget));
          expect(box.right, lessThanOrEqualTo(width));
        }
      }
      expect(tester.takeException(), isNull);
      await tester.leave();
    });
  }

  testWidgets('a common phone shows all six times side by side', (
    tester,
  ) async {
    await tester.open(
      TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13)),
      '/month',
      size: const Size(376, 9000),
    );
    for (final time in find.text('19:40').evaluate()) {
      expect(
        tester.getRect(find.byWidget(time.widget)).right,
        lessThanOrEqualTo(376 - 12),
      );
    }
    await tester.leave();
  });

  testWidgets('a long name stands on one line with its time', (tester) async {
    tester.useWindow(const Size(360, 9000), textScale: 2);
    for (final clock in ClockFormat.values) {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: .german, clock: clock),
        ),
      );

      await tester.pumpWidget(app.wrap(const AscendApp()));
      await tester.settle(10);
      await tester.go('/month');
      final name = tester.getRect(find.text('Sonnenaufgang').first);
      final time = tester.getRect(find.textContaining('6:30').first);
      expect(time.left, greaterThan(name.right - 1));
      expect(time.top, lessThan(name.bottom));
      expect(time.right, lessThanOrEqualTo(360));
      expect(tester.takeException(), isNull);
      await tester.leave();
    }
  });

  testWidgets('a day number stands on one line', (tester) async {
    // In this font some digits are wider than others.
    final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));
    await tester.open(app, '/month', size: const Size(412, 9000));
    final heights = {
      for (var day = 1; day <= 31; day++)
        for (final text in find.text('$day').evaluate())
          if ((text.widget as Text).textAlign == TextAlign.center)
            tester.getSize(find.byWidget(text.widget)).height,
    };
    expect(heights, hasLength(1));
    for (final day in ['20', '24', '26', '29', '30']) {
      final number = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text(day).first,
          matching: find.byType(RichText),
        ),
      );
      expect(
        number.getMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(number.size.width),
      );
    }
    await tester.leave();
  });

  testWidgets('the Hijri month opens at today, which stays one tap away', (
    tester,
  ) async {
    // 24 Shawwal, in the second half of the page.
    final app = TestApp(now: local('Africa/Algiers', 2026, 4, 12, 13));
    await tester.open(app, '/month', size: const Size(412, 800));
    final row = find.byWidgetPredicate(
      (w) =>
          w is Semantics &&
          (w.properties.selected ?? false) &&
          (w.properties.label ?? '').contains('April 12'),
    );
    final arrow = find.byTooltip('Back to top');
    Future<void> expectToday() async {
      await tester.load();
      expect(tester.getCenter(row).dy, inInclusiveRange(100, 700));
    }

    await expectToday();
    await tester.tap(arrow);
    await tester.load();
    expect(arrow, findsNothing);
    final hijri = tester.getCenter(find.text('Hijri'));
    expect(hijri.dx, lessThan(tester.getCenter(find.text('Gregorian')).dx));
    expect(find.textContaining('Shawwal 1447').hitTestable(), findsWidgets);

    await tester.tap(find.text('Today').hitTestable());
    await expectToday();

    // Also from another month.
    await tester.tap(arrow);
    await tester.load();
    await tester.tap(find.byTooltip('Next month'));
    await tester.load();
    expect(row, findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.load();
    await tester.tap(find.text('Today').hitTestable());
    await expectToday();
    await tester.leave();
  });

  testWidgets('a Hijri month that began last year offers this year', (
    tester,
  ) async {
    final app = TestApp(now: local('Africa/Algiers', 2027, 1, 2, 13));
    await tester.open(app, '/month', size: const Size(412, 800));
    await tester.tap(find.byTooltip('Back to top'));
    await tester.load();
    await tester.tap(find.byTooltip('Download prayer times'));
    await tester.load();
    expect(find.text('2027'), findsOneWidget);
    expect(find.text('2026'), findsNothing);
    await tester.leave();
  });
}
