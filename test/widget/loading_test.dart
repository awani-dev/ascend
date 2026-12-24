import 'dart:io';

import 'package:ascend/app.dart';
import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_lists.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../support/fakes.dart';

const _failed = 'This could not be loaded.';

/// Cannot read its file for as long as [isBroken].
final class _FailingQuran extends EmptyQuran {
  bool isBroken = true;

  Future<List<T>> _read<T>(List<T> content) async =>
      isBroken ? throw const FileSystemException('full') : content;

  @override
  Future<List<Surah>> surahs() => _read(const [
    Surah(
      number: 1,
      nameArabic: 'الفاتحة',
      nameLatin: 'Al-Fatihah',
      meaning: 'The Opener',
      ayahCount: 7,
      isMeccan: true,
    ),
  ]);

  @override
  Future<List<Ayah>> search(String query, {int limit = 100}) => _read([
    for (var i = 0; i < limit; i++)
      Ayah(ref: (surah: 1, ayah: i % 7 + 1), page: 1, juz: 1, text: 'text'),
  ]);
}

final class _FailingAthkar extends EmptyAthkar {
  bool isBroken = true;

  @override
  Future<List<AthkarCategory>> categories() async => isBroken
      ? throw const FileSystemException('full')
      : const [
          AthkarCategory(
            id: AthkarCategory.morningId,
            titleArabic: 'أذكار الصباح',
            titleEnglish: 'Morning athkar',
            count: 1,
          ),
        ];

  @override
  Future<List<Dhikr>> items(String categoryId) async => isBroken
      ? throw const FileSystemException('full')
      : const [Dhikr(id: 1, arabic: 'text', repeat: 1, source: 'source')];
}

extension on WidgetTester {
  /// Files and the database need real time.
  Future<void> settle([int steps = 8]) async {
    for (var i = 0; i < steps; i++) {
      await runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> open(TestApp app, String page) async {
    view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(app.wrap(const AscendApp()));
    await settle();
    GoRouter.of(element(find.byType(NavigationBar))).go(page);
    await settle();
  }

  Future<void> tapOn(Finder target) async {
    await ensureVisible(target);
    await settle(3);
    await tap(target);
    await settle();
  }

  Future<void> stop() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 30));
  }
}

void main() {
  final now = local('Africa/Algiers', 2026, 5, 7, 13);

  testWidgets('a Quran that cannot be read says so, and can be tried again', (
    tester,
  ) async {
    final quran = _FailingQuran();
    await tester.open(TestApp(now: now, quran: quran), '/quran');
    expect(find.text(_failed), findsOneWidget);
    quran.isBroken = false;
    await tester.tapOn(find.text('Try again'));
    expect(find.text(_failed), findsNothing);
    expect(find.text('Al-Fatihah'), findsWidgets);
    // Making the button visible scrolled the page.
    await tester.drag(find.text('Al-Fatihah').first, const Offset(0, 400));
    await tester.settle();

    // A search that fails is not a search without results.
    quran.isBroken = true;
    await tester.enterText(find.byType(TextField), 'mercy');
    await tester.settle();
    expect(find.text('Nothing found'), findsNothing);
    expect(find.text(_failed), findsOneWidget);
    quran.isBroken = false;
    await tester.tap(find.text('Try again'));
    await tester.settle();
    final results = find.descendant(
      of: find.byType(QuranSearchResults),
      matching: find.byType(Scrollable),
    );
    for (var i = 0; i < 30; i++) {
      await tester.drag(results, const Offset(0, -800));
      await tester.settle(1);
    }
    expect(find.textContaining('first 100 verses'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('athkar that cannot be read say so', (tester) async {
    final athkar = _FailingAthkar();
    final app = TestApp(now: now, athkar: athkar);
    await tester.open(app, '/athkar');
    expect(find.text(_failed), findsOneWidget);
    // The counters do not need them.
    expect(find.text('Dhikr counter'), findsOneWidget);
    GoRouter.of(tester.element(find.byType(NavigationBar)))
        .go('/read-athkar/morning');
    await tester.settle();
    expect(find.text(_failed), findsOneWidget);
    athkar.isBroken = false;
    await tester.tapOn(find.text('Try again'));
    expect(find.text('text'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('a search is cleared with one tap', (tester) async {
    await tester.open(TestApp(now: now), '/settings');
    expect(find.byTooltip('Clear text'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.settle();
    expect(find.text('Location'), findsNothing);
    await tester.tapOn(find.byTooltip('Clear text'));
    expect(find.text('zzz'), findsNothing);
    expect(find.text('Location'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('a typed time zone counts, and an unknown one is refused', (
    tester,
  ) async {
    final app = TestApp(now: now);
    await tester.open(app, '/location');
    await tester.tapOn(find.text('Enter coordinates'));
    final zone = find.widgetWithText(TextField, 'Time zone');
    final save = find.text('Use these coordinates');
    await tester.ensureVisible(zone);
    await tester.enterText(zone, 'Mars/Base');
    await tester.settle();
    await tester.tapOn(save);
    expect(find.text('Choose a time zone from the list.'), findsOneWidget);
    expect(app.store.value.place, algiers);

    await tester.enterText(zone, 'america/new york');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.settle();
    await tester.tapOn(save);
    expect(find.text('Choose a time zone from the list.'), findsNothing);
    expect(app.store.value.place?.zoneId, 'America/New_York');
    await tester.stop();
  });

  testWidgets('a reminder opens its athkar, with the others below', (
    tester,
  ) async {
    final athkar = _FailingAthkar()..isBroken = false;
    await tester.open(TestApp(now: now, athkar: athkar), '/athkar/morning');
    expect(find.text('text'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.text('Dhikr counter'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('an address that leads nowhere opens the page above it', (
    tester,
  ) async {
    for (final (address, shown) in [
      ('/section/nothing', 'Location'),
      ('/tasbeeh/nothing', 'Dhikr counter'),
      ('/read/115/1', 'Quran'),
      ('/read/x/y', 'Quran'),
    ]) {
      await tester.open(TestApp(now: now), address);
      expect(find.text(shown), findsWidgets, reason: address);
      expect(tester.takeException(), isNull, reason: address);
      await tester.stop();
    }
  });

  group('content databases', () {
    late Directory directory;
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      directory = Directory.systemTemp.createTempSync('ascend');
    });

    test('are tried again after a failure', () async {
      // A file where the folder should be.
      final blocked = File(p.join(directory.path, 'assets'))
        ..writeAsStringSync('');
      final assets = AssetDatabases(Directory(blocked.path));
      final athkar = SqliteAthkarRepository(assets, openInMemoryUserDatabase());
      await expectLater(
        athkar.categories(),
        throwsA(isA<FileSystemException>()),
      );
      blocked.deleteSync();
      expect(await athkar.categories(), isNotEmpty);
    });

    test('replace the copies of earlier versions', () async {
      for (final name in ['v1-athkar.db', 'v1-quran.db', 'v9-athkar.db']) {
        File(p.join(directory.path, name)).writeAsStringSync('');
      }
      await AssetDatabases(directory).open('athkar.db');
      final names = {
        for (final file in directory.listSync()) p.basename(file.path),
      };
      expect(names, isNot(contains('v1-athkar.db')));
      expect(names, containsAll(['v1-quran.db', 'v9-athkar.db']));
    });
  });
}
