import 'dart:async';
import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/skeleton.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/quran/domain/quran.dart';
import 'package:ascend/features/quran/presentation/quran_lists.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:skeletonizer/skeletonizer.dart' show Skeletonizer;

import '../support/fakes.dart';
import '../support/tester.dart';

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
      Ayah(
        ref: (surah: 1, ayah: i % 7 + 1),
        page: 1,
        juz: 1,
        text: 'text',
        meanings: const {},
        footnotes: '',
      ),
  ]);
}

/// Never answers.
final class _WaitingQuran extends EmptyQuran {
  @override
  Future<List<Surah>> surahs() => Completer<List<Surah>>().future;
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
    await tester.load();

    // A search that fails is not a search without results.
    quran.isBroken = true;
    await tester.enterText(find.byType(TextField), 'mercy');
    await tester.load();
    expect(find.text('Nothing found'), findsNothing);
    expect(find.text(_failed), findsOneWidget);
    quran.isBroken = false;
    await tester.tap(find.text('Try again'));
    await tester.load();
    final results = find.descendant(
      of: find.byType(QuranSearchResults),
      matching: find.byType(Scrollable),
    );
    for (var i = 0; i < 30; i++) {
      await tester.drag(results, const Offset(0, -800));
      await tester.load(1);
    }
    expect(find.textContaining('first 100 verses'), findsOneWidget);
    await tester.leave(30);
  });

  testWidgets('a page that waits shows its outline, but not at once', (
    tester,
  ) async {
    for (final path in ['/quran', '/read']) {
      await tester.open(TestApp(now: now, quran: _WaitingQuran()), path);
      expect(find.bySubtype<Skeletonizer>(), findsWidgets, reason: path);
      expect(find.text(_failed), findsNothing);
      await tester.leave(30);
    }

    await tester.pumpWidget(
      const MaterialApp(home: Material(child: Skeleton())),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.bySubtype<Skeletonizer>(), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.bySubtype<Skeletonizer>(), findsOneWidget);
    // It has nothing to tell a screen reader.
    expect(find.semantics.byLabel(RegExp('.')), findsNothing);
  });

  testWidgets('athkar that cannot be read say so', (tester) async {
    final athkar = _FailingAthkar();
    final app = TestApp(now: now, athkar: athkar);
    await tester.open(app, '/athkar');
    expect(find.text(_failed), findsOneWidget);
    // The counters do not need them.
    expect(find.text('Dhikr counter'), findsOneWidget);
    await tester.go('/read-athkar/morning');
    expect(find.text(_failed), findsOneWidget);
    athkar.isBroken = false;
    await tester.tapOn(find.text('Try again'));
    expect(find.text('text'), findsOneWidget);
    await tester.leave(30);
  });

  testWidgets('a search is cleared with one tap', (tester) async {
    await tester.open(TestApp(now: now), '/settings');
    expect(find.byTooltip('Clear text'), findsNothing);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.load();
    expect(find.text('Location'), findsNothing);
    await tester.tapOn(find.byTooltip('Clear text'));
    expect(find.text('zzz'), findsNothing);
    expect(find.text('Location'), findsOneWidget);
    await tester.leave(30);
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
    await tester.load();
    await tester.tapOn(save);
    expect(find.text('Choose a time zone from the list.'), findsOneWidget);
    expect(app.store.value.place, algiers);

    await tester.enterText(zone, 'america/new york');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.load();
    await tester.tapOn(save);
    expect(find.text('Choose a time zone from the list.'), findsNothing);
    expect(app.store.value.place?.zoneId, 'America/New_York');
    await tester.leave(30);
  });

  testWidgets('a reminder opens its athkar, with the others below', (
    tester,
  ) async {
    final athkar = _FailingAthkar()..isBroken = false;
    await tester.open(TestApp(now: now, athkar: athkar), '/athkar/morning');
    expect(find.text('text'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.load();
    expect(find.text('Dhikr counter'), findsOneWidget);
    await tester.leave(30);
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
      await tester.leave(30);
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
