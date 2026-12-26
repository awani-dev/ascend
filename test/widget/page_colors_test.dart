import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/prayer_times/presentation/qibla_scene.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/zad/domain/hifz.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assets.dart';
import '../support/fakes.dart';
import '../support/tester.dart';

/// Colours and thickness that the user chose, and one set of athkar after
/// another.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases();

  setUpAll(initializeDateFormatting);

  TestApp newApp(AppearanceSettings appearance, [QuranPage page = .app]) =>
      TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          appearance: appearance,
          quran: QuranSettings(page: page),
        ),
        quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
        athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
      );

  Future<void> addVerse(TestApp app) => app.services.zad.save([
    HifzAyah(
      ref: (surah: 112, ayah: 1),
      place: 0,
      memory: Memory(
        step: 2,
        due: CivilDate(2026, 3, 10),
        last: CivilDate(2026, 3, 6),
      ),
    ),
  ]);

  double thickness(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator).hitTestable().first,
      )
      .minHeight!;

  for (final (mode, page) in [
    (AppThemeMode.dark, QuranPage.sepia),
    (AppThemeMode.light, QuranPage.night),
  ]) {
    testWidgets('the ${page.name} page in a ${mode.name} app has a readable '
        'title', (tester) async {
      final app = newApp(AppearanceSettings(themeMode: mode), page);
      await addVerse(app);
      await tester.open(app, '/zad/session');
      final title = find.text('Al-Ikhlaas 1');
      final surface = Theme.of(tester.element(title)).colorScheme.surface;
      final paragraph = tester.renderObject<RenderParagraph>(title);
      final ink = paragraph.text.style!.color!;
      expect(
        (ink.computeLuminance() - surface.computeLuminance()).abs(),
        greaterThan(0.4),
      );
      await tester.leave(10);
    });
  }

  testWidgets('progress bars have the chosen thickness', (tester) async {
    final app = newApp(const AppearanceSettings(progressThickness: 150));
    await addVerse(app);
    await tester.open(app, '/zad/session');
    expect(thickness(tester), 9);
    await tester.go('/read/2/1');
    expect(thickness(tester), 4.5);
    expect(tester.takeException(), isNull);
    await tester.leave(10);
  });

  testWidgets('one set of athkar can follow another', (tester) async {
    final app = newApp(const AppearanceSettings());
    await tester.open(app, '/read-athkar/morning');
    await tester.go('/read-athkar/ch97');
    expect(tester.takeException(), isNull);
    expect(find.textContaining(RegExp(r'^1 / \d+$')), findsOne);
    await tester.leave(10);
  });

  test('the Qibla view is drawn again for another background', () {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.teal);
    final black = scheme.copyWith(surface: Colors.black);
    expect(SceneTones.of(scheme), SceneTones.of(scheme));
    expect(SceneTones.of(scheme), isNot(SceneTones.of(black)));
  });
}
