import 'package:ascend/app.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

/// Every step of the setup in every language, on a small phone with double
/// text. Words that do not fit show up as an overflow, which fails the test.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(initializeDateFormatting);

  testWidgets('the setup fits in every language with double text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
    }

    final problems = <String>[];
    for (final language in AppLanguage.values) {
      tester.platformDispatcher.localeTestValue = Locale(language.code);
      for (final place in [null, algiers]) {
        final app = TestApp(
          now: local('Africa/Algiers', 2026, 3, 10, 13),
          settings: AppSettings(
            place: place,
            display: DisplaySettings(language: language),
          ),
        );
        await tester.pumpWidget(app.wrap(const AscendApp()));
        await settle();
        // Without a place the second step is the last one that can be reached.
        for (var step = 1; step <= (place == null ? 2 : 5); step++) {
          final error = tester.takeException();
          if (error != null) problems.add('${language.name}, $step: $error');
          if (step == 5) break;
          await tester.tap(find.byType(FilledButton).last, warnIfMissed: false);
          await settle();
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      }
    }
    expect(problems, isEmpty);
  });
}
