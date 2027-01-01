import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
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
      font: 'custom_1.ttf',
    ),
    customFonts: {'custom_1.ttf': 'Mine'},
  );

  testWidgets('a page goes back to its defaults, and only that', (
    tester,
  ) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: changed,
    );
    await tester.open(app, '/section/appearance');
    final before = app.store.value;
    await tester.tapOn(find.text('Reset this page'));
    // The font is no longer used, but stays in the list.
    expect(
      app.store.value.toJson(),
      before.copyWith(appearance: const AppearanceSettings()).toJson(),
    );

    // The way back also works from another page.
    await tester.go('/section/display');
    await tester.tap(find.text('Undo'));
    await tester.load();
    expect(app.store.value.toJson(), before.toJson());
    await tester.leave(6);
  });
}
