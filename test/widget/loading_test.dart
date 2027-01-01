import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/skeleton.dart';
import 'package:ascend/features/location/data/location_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:skeletonizer/skeletonizer.dart' show Skeletonizer;

import '../support/fakes.dart';
import '../support/tester.dart';

void main() {
  final now = local('Africa/Algiers', 2026, 5, 7, 13);

  testWidgets('a page that waits shows its outline, but not at once', (
    tester,
  ) async {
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

  testWidgets('an address that leads nowhere opens the page above it', (
    tester,
  ) async {
    for (final (address, shown) in [
      ('/section/nothing', 'Location'),
      // Links of earlier versions.
      ('/quran', 'Dhuhr'),
      ('/athkar/morning', 'Dhuhr'),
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
      final cities = SqliteCityRepository(assets);
      await expectLater(
        cities.search('algiers'),
        throwsA(isA<FileSystemException>()),
      );
      blocked.deleteSync();
      expect(await cities.search('algiers'), isNotEmpty);
    });
  });
}
