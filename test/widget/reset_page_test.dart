import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/zad/domain/zad_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

void main() {
  setUpAll(initializeDateFormatting);

  const changed = AppSettings(
    onboarded: true,
    place: algiers,
    appearance: AppearanceSettings(
      themeMode: AppThemeMode.dark,
      athkarFontSize: 40,
      belowSize: 150,
      arabicFont: ArabicFont.lateef,
      words: {
        (Words.translation, TextPlace.quran): false,
        (Words.translation, TextPlace.athkar): false,
        (Words.translation, TextPlace.counter): false,
      },
    ),
    athkar: AthkarSettings(dailyReset: false, morningReminder: Minutes(20)),
    quran: QuranSettings(
      fontSize: 40,
      belowSize: 150,
      meaning: QuranMeaning.mukhtasar,
    ),
    zad: ZadSettings(minutes: 30),
  );
  const fresh = AppSettings();

  for (final (page, expected) in [
    ('appearance', changed.copyWith(appearance: fresh.appearance)),
    (
      'athkar',
      changed.copyWith(
        athkar: fresh.athkar,
        appearance: const AppearanceSettings(
          themeMode: AppThemeMode.dark,
          words: {
            (Words.translation, TextPlace.quran): false,
            (Words.translation, TextPlace.counter): false,
          },
        ),
      ),
    ),
    (
      'quran',
      changed.copyWith(
        quran: const QuranSettings(meaning: QuranMeaning.mukhtasar),
        zad: fresh.zad,
        appearance: changed.appearance.copyWith(
          words: {
            (Words.translation, TextPlace.athkar): false,
            (Words.translation, TextPlace.counter): false,
          },
        ),
      ),
    ),
  ]) {
    testWidgets('$page goes back to its defaults, and only that', (
      tester,
    ) async {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: changed,
      );
      await tester.open(app, '/section/$page');
      await tester.tapOn(find.text('Reset this page'));
      expect(app.store.value.toJson(), expected.toJson());

      // The way back also works from another page.
      await tester.go('/section/display');
      await tester.tap(find.text('Undo'));
      await tester.load();
      expect(app.store.value.toJson(), changed.toJson());
      await tester.leave(6);
    });
  }
}
