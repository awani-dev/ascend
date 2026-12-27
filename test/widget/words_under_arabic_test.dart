import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/sharing/presentation/text_picture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assets.dart';
import '../support/fakes.dart';
import '../support/tester.dart';

/// Translation and transliteration: one switch each, for the whole app.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases();
  setUpAll(initializeDateFormatting);

  TestApp build({
    AppLanguage language = AppLanguage.english,
    QuranLayout layout = QuranLayout.ayah,
  }) => TestApp(
    now: local('Africa/Algiers', 2026, 3, 10, 13),
    settings: AppSettings(
      onboarded: true,
      place: algiers,
      display: DisplaySettings(language: language),
      quran: QuranSettings(layout: layout),
    ),
    quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
    athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
  );

  Finder words(String text) => find.textContaining(text, findRichText: true);
  final verse = words('praise is [due] to Allāh, Lord');
  final dhikr = words('Say, He is Allah');
  final sound = words('Qul huwallahu ahad');

  testWidgets('a switch counts for the Quran, athkar, counters and images', (
    tester,
  ) async {
    final app = build();
    Future<void> expectWords({
      required bool translation,
      required bool transliteration,
    }) async {
      final (some, all) = (
        translation ? findsWidgets : findsNothing,
        transliteration ? findsWidgets : findsNothing,
      );
      await tester.go('/read/1/2');
      expect(verse, some);
      await tester.go('/tasbeeh/tahlil');
      expect(words('lahul-mulku wa lahul-hamdu'), all);
      expect(words('None has the right to be worshipped'), some);
      await tester.tapOn(find.byTooltip('Share or save as an image'));
      final picture = tester.widget<TextPicture>(find.byType(TextPicture));
      expect(picture.words, translation ? isNotNull : isNull);
      expect(picture.latin, transliteration ? isNotNull : isNull);
      await tester.tapAt(const Offset(200, 20));
      await tester.load();
      await tester.go('/read-athkar/morning');
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.load();
      expect(dhikr, some);
      expect(sound, all);
    }

    await tester.open(app, '/');
    await expectWords(translation: true, transliteration: true);
    // Off with the Quran, and off with the athkar.
    await tester.go('/section/quran');
    await tester.tapOn(find.widgetWithText(SwitchListTile, 'Translation'));
    await expectWords(translation: false, transliteration: true);
    await tester.go('/section/athkar');
    await tester.tapOn(find.widgetWithText(SwitchListTile, 'Transliteration'));
    await expectWords(translation: false, transliteration: false);
    await tester.leave(6);
  });

  testWidgets('a verse opens its footnotes and the commentaries', (
    tester,
  ) async {
    final app = build();
    await tester.open(app, '/read/1/2');
    await tester.tapOn(verse);
    expect(words('[4]- When referring to Allāh'), findsOne);
    expect(
      find.text('Noor International Center · QuranEnc.com 1.1.2'),
      findsOne,
    );
    await tester.tapOn(find.text('Al-Mukhtasar'));
    expect(words('والعالمون جمع عالَم'), findsOne);
    await tester.tapAt(const Offset(200, 20));
    await tester.load();
    // The one read last.
    await tester.tapOn(find.text('Meaning and tafsir').hitTestable());
    expect(words('والعالمون جمع عالَم'), findsOne);
    await tester.leave(6);
  });

  testWidgets('continuous text keeps its meanings behind a verse', (
    tester,
  ) async {
    await tester.open(build(layout: QuranLayout.flowing), '/read/112/1');
    expect(words('Eternal Refuge'), findsNothing);
    await tester.leave(6);

    await tester.open(build(layout: QuranLayout.verses), '/read/112/1');
    expect(words('Eternal Refuge'), findsOne);
    await tester.tap(words('Eternal Refuge'));
    await tester.load();
    await tester.tapOn(find.text('Meaning and tafsir'));
    expect(words('[2012]- He who is absolute'), findsOne);
    await tester.leave(6);
  });

  testWidgets('in Arabic they are off until they are switched on', (
    tester,
  ) async {
    await tester.open(build(language: AppLanguage.arabic), '/read/1/2');
    expect(verse, findsNothing);
    await tester.tapOn(find.text('المعنى والتفسير').hitTestable());
    expect(find.text('الترجمة'), findsNothing);
    expect(words('الثناء على الله بصفاته'), findsOne);
    await tester.tapAt(const Offset(200, 20));
    await tester.load();
    await tester.go('/section/quran');
    await tester.tapOn(find.widgetWithText(SwitchListTile, 'الترجمة'));
    await tester.go('/read/1/2');
    expect(verse, findsOne);
    await tester.leave(6);
  });
}
