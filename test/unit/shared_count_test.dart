import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/tasbeeh.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_counts.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/athkar/presentation/athkar_reader_screen.dart';
import 'package:ascend/features/athkar/presentation/tasbeeh_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

const _zone = 'Africa/Algiers';

/// The counter and the morning athkar have dhikr in common, with one count.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final folder = Directory.systemTemp.createTempSync('ascend_shared');
  final assets = AssetDatabases(folder);
  tearDownAll(() async {
    (await assets.open('athkar.db')).close();
    folder.deleteSync(recursive: true);
  });
  final athkar = SqliteAthkarRepository(assets, openInMemoryUserDatabase());
  Tasbeeh counter(String id) => tasbeehList.firstWhere((t) => t.id == id);

  late TestApp app;
  late ProviderContainer container;

  void startAt(
    DateTime now, {
    AthkarSettings settings = const AthkarSettings(),
  }) {
    app = TestApp(now: now, athkar: athkar);
    container = ProviderContainer(
      overrides: [
        servicesProvider.overrideWithValue(app.services),
        initialSettingsProvider.overrideWithValue(
          app.initial.copyWith(athkar: settings),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(tasbeehProvider, (_, _) {});
  }

  String session(String set) => container.read(athkarSessionKeyProvider(set));

  Future<Map<int, int>> progress(String set) {
    final provider = athkarProgressProvider(session(set));
    container.listen(provider, (_, _) {});
    return container.read(provider.future);
  }

  test(
    'only the same words with the same number and narration share',
    () async {
      final morning = await athkar.items(AthkarCategory.morningId);
      final shared = sharedCounters(morning);
      expect(shared.values.map((t) => t.id), ['tahlil', 'istighfar']);
      for (final MapEntry(key: id, value: item) in shared.entries) {
        final dhikr = morning.firstWhere((d) => d.id == id);
        final source = dhikr.sourceEnglish ?? dhikr.source;
        for (final number in RegExp(r'\d{4}').allMatches(item.source.en)) {
          expect(source, contains(number[0]), reason: item.id);
        }
      }
      // The other hundred of the morning rests on another narration.
      final other = morning.singleWhere(
        (d) => d.repeat == 100 && !shared.containsKey(d.id),
      );
      expect(other.source, contains('2692'));
      expect(counter('subhanWaBihamdih').source.en, isNot(contains('2692')));
      // Nothing left the athkar, and the words for the morning only are there.
      expect(morning, hasLength(19));
      expect(await athkar.items(AthkarCategory.eveningId), hasLength(17));
      expect(tasbeehList.map((t) => t.id), isNot(contains('adadaKhalqih')));
    },
  );

  test('a count made in one place is there in the other', () async {
    startAt(local(_zone, 2026, 3, 10, 7));
    final morning = await athkar.items(AthkarCategory.morningId);
    final id = sharedCounters(morning).entries
        .firstWhere((e) => e.value.id == 'istighfar')
        .key;
    final dhikr = morning.firstWhere((d) => d.id == id);
    final item = counter('istighfar');
    await container.read(tasbeehProvider.future);
    container.read(tasbeehProvider.notifier).select(counter('hawqala'));

    expect((await progress('morning'))[id], 0);
    final reader = container.read(
      athkarProgressProvider(session('morning')).notifier,
    );
    for (var i = 1; i <= 3; i++) {
      expect(reader.count(dhikr), i);
    }
    expect(container.read(tasbeehProvider).value!.of(item), 3);
    // The counter still goes on where it was.
    expect(container.read(tasbeehProvider).value!.last, 'hawqala');

    for (var i = 0; i < 120; i++) {
      container.read(tasbeehProvider.notifier).tap(item);
    }
    expect((await progress('morning'))[id], 100);
    expect(container.read(tasbeehProvider).value!.of(item), 123);

    await reader.reset();
    expect((await progress('morning'))[id], 0);
    expect(container.read(tasbeehProvider).value!.of(item), 0);
  });

  test('both begin anew at Fajr, not at midnight', () async {
    startAt(local(_zone, 2026, 3, 10, 22));
    final item = counter('tahlil');
    await container.read(tasbeehProvider.future);
    container.read(tasbeehProvider.notifier).tap(item);
    for (final (hour, count) in [(0, 1), (4, 1), (5, 0)]) {
      app.clock.now = local(_zone, 2026, 3, 11, hour, 1);
      container.invalidate(nowProvider);
      final counts = await container.read(tasbeehProvider.future);
      expect(counts.of(item), count, reason: '$hour');
    }
  });

  test('without the daily reset each place keeps its own count', () async {
    startAt(
      local(_zone, 2026, 3, 10, 7),
      settings: const AthkarSettings(dailyReset: false),
    );
    final item = counter('tahlil');
    await container.read(tasbeehProvider.future);
    container.read(tasbeehProvider.notifier).tap(item);
    expect(await progress('morning'), isEmpty);
  });
}
