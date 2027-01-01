import 'dart:io';

import 'package:ascend/features/notifications/presentation/notification_previews.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// A table that is too wide does not report an overflow, so this measures it.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);

  testWidgets('the prayers fit in the countdown preview with AM and PM', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final font in ['Inter', 'Cairo']) {
        final file = File('assets/fonts/$font-Variable.ttf');
        await (FontLoader(
          font,
        )..addFont(file.readAsBytes().then(ByteData.sublistView))).load();
      }
    });
    final tooWide = <String>[];
    var tables = 0;
    for (final language in AppLanguage.values) {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(
            language: language,
            clock: ClockFormat.twelveHours,
          ),
        ),
      );
      await tester.open(app, '/section/countdown', size: const Size(360, 800));
      final card = tester.getRect(find.byType(CountdownPreview));
      final table = find.descendant(
        of: find.byType(CountdownPreview),
        matching: find.byType(Table),
      );
      if (table.evaluate().isNotEmpty) tables++;
      for (final text
          in find
              .descendant(of: table, matching: find.byType(Text))
              .evaluate()) {
        final box = tester.getRect(find.byWidget(text.widget));
        if (box.left < card.left + 16 || box.right > card.right - 16) {
          tooWide.add('${language.name}: ${text.widget}');
        }
      }
      await tester.leave();
    }
    expect(tables, greaterThan(0));
    expect(tooWide, isEmpty);
  });
}
