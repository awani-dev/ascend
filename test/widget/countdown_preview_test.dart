import 'dart:io';

import 'package:ascend/features/notifications/presentation/notification_previews.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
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
    const fonts = [InterfaceFont.inter, InterfaceFont.lexend];
    await tester.runAsync(() async {
      for (final font in fonts) {
        final file = File('assets/fonts/${font.family}-Variable.ttf');
        await (FontLoader(
          font.family!,
        )..addFont(file.readAsBytes().then(ByteData.sublistView))).load();
      }
    });
    final tooWide = <String>[];
    var tables = 0;
    for (final font in fonts) {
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
            appearance: AppearanceSettings(interfaceFont: font),
          ),
        );
        await tester.open(
          app,
          '/section/countdown',
          size: const Size(360, 800),
        );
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
            tooWide.add('${font.name} ${language.name}: ${text.widget}');
          }
        }
        await tester.leave();
      }
    }
    expect(tables, greaterThan(0));
    expect(tooWide, isEmpty);
  });
}
