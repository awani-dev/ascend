import 'package:ascend/core/controls/words_switches.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/verse_meaning.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/sharing/presentation/text_picture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assets.dart';
import '../support/fakes.dart';
import '../support/tester.dart';

/// What stands under the Arabic, in the whole app or at one place.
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

  testWidgets('each place shows what was chosen for it', (tester) async {
    final app = build();
    Future<void> expectWords({
      required (bool, bool, bool) translation,
      required (bool, bool) transliteration,
      required (bool, bool) reward,
    }) async {
      Matcher some(bool isShown) => isShown ? findsWidgets : findsNothing;
      await tester.go('/read/1/2');
      expect(verse, some(translation.$1));
      await tester.go('/read-athkar/morning');
      expect(words('Allah! There is none worthy'), some(translation.$2));
      expect(words('minash-shaytanir-rajim'), some(transliteration.$1));
      expect(find.byIcon(Icons.lightbulb_outlined), some(reward.$1));
      await tester.go('/tasbeeh/tahlil');
      expect(words('None has the right to be'), some(translation.$3));
      expect(words('lahul-mulku wa lahul-hamdu'), some(transliteration.$2));
      expect(words('a reward like freeing ten'), some(reward.$2));
      // An image starts as its page is.
      await tester.tapOn(find.byTooltip('Share or save as an image'));
      final picture = tester.widget<TextPicture>(find.byType(TextPicture));
      expect(picture.words, translation.$3 ? isNotNull : isNull);
      expect(picture.latin, transliteration.$2 ? isNotNull : isNull);
      expect(picture.reward, reward.$2 ? isNotNull : isNull);
      await tester.tapAt(const Offset(200, 20));
      await tester.load();
    }

    Finder chip(String name) => find.widgetWithText(FilterChip, name);
    // So high that the whole of a long dhikr is built.
    await tester.open(app, '/', size: const Size(412, 3000));
    await expectWords(
      translation: (true, true, true),
      transliteration: (true, true),
      reward: (true, true),
    );

    // Two taps from the page, and only for this place.
    await tester.go('/read-athkar/morning');
    await tester.tap(find.byTooltip('Text and page'));
    await tester.load();
    // The sample goes along.
    expect(words('beloved to the Most Merciful'), findsOne);
    await tester.tap(chip('Transliteration'));
    await tester.tap(chip('Reward'));
    await tester.load();
    expect(words('beloved to the Most Merciful'), findsNothing);
    await tester.go('/read/1/2');
    await tester.tap(find.byTooltip('Text and page').hitTestable());
    await tester.load();
    expect(chip('Transliteration'), findsNothing);
    await tester.tap(chip('Translation'));
    await tester.load();
    await expectWords(
      translation: (false, true, true),
      transliteration: (false, true),
      reward: (false, true),
    );

    // A switch in the settings counts for all, and names the places under it.
    await tester.go('/section/appearance');
    Finder everywhere(String name) => find.widgetWithText(SwitchListTile, name);
    Finder place(String name) => find.descendant(
      of: find.ancestor(
        of: everywhere('Translation'),
        matching: find.byType(WordsEverywhere),
      ),
      matching: chip(name),
    );
    await tester.tapOn(place('Quran'));
    await tester.tapOn(place('Counter'));
    await tester.tapOn(everywhere('Transliteration'));
    await tester.tapOn(everywhere('Reward'));
    await expectWords(
      translation: (true, true, false),
      transliteration: (false, false),
      reward: (false, false),
    );
    await tester.leave(6);
  });

  testWidgets('a set offers only what its texts have', (tester) async {
    await tester.open(build(), '/read-athkar/ch1');
    await tester.tap(find.byTooltip('Text and page'));
    await tester.load();
    expect(find.widgetWithText(FilterChip, 'Translation'), findsOne);
    expect(find.widgetWithText(FilterChip, 'Transliteration'), findsNothing);
    await tester.leave(6);
  });

  testWidgets('what stands under the Arabic has a size of its own', (
    tester,
  ) async {
    final bigger = find.byTooltip('Increase Size below the Arabic');
    double sizeOf(Finder text) =>
        tester.widget<RichText>(text).text.style!.fontSize!;
    double size() => sizeOf(words('None has the right to be'));
    double verseSize() => sizeOf(verse);
    await tester.open(build(), '/read/1/2');
    final before = verseSize();
    await tester.go('/tasbeeh/tahlil');
    final small = size();
    await tester.tap(find.byTooltip('Counter settings'));
    await tester.load();
    await tester.tapOn(bigger);
    await tester.tapOn(bigger);
    // With nothing under the Arabic there is no size to choose.
    for (final name in ['Translation', 'Transliteration', 'Reward']) {
      await tester.tapOn(find.widgetWithText(FilterChip, name));
    }
    expect(bigger, findsNothing);
    await tester.tapOn(find.widgetWithText(FilterChip, 'Translation'));
    expect(bigger, findsOne);
    // The Quran has its own.
    await tester.go('/read/1/2');
    expect(verseSize(), before);
    await tester.go('/tasbeeh/tahlil');
    expect(size(), moreOrLessEquals(small * 1.2));
    await tester.go('/read/1/2');
    final published = tester.widget<RichText>(verse).text.toPlainText();
    await tester.tap(find.byTooltip('Text and page').hitTestable());
    await tester.load();
    expect(find.text(published.replaceAll(footnoteMark, '')), findsOne);
    await tester.tapOn(bigger);
    await tester.binding.handlePopRoute();
    await tester.load();
    expect(verseSize(), moreOrLessEquals(before * 1.1));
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
    await tester.tapOn(find.widgetWithText(FilterChip, 'الترجمة'));
    await tester.go('/read/1/2');
    expect(verse, findsOne);
    await tester.leave(6);
  });
}
