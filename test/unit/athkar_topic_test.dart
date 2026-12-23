import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/athkar_topic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every chapter belongs to exactly one topic', () async {
    final directory = Directory.systemTemp.createTempSync('ascend_topics');
    final assets = AssetDatabases(directory);
    final categories = await SqliteAthkarRepository(
      assets,
      openInMemoryUserDatabase(),
    ).categories();
    (await assets.open('athkar.db')).close();
    directory.deleteSync(recursive: true);

    final sorted = [
      for (final topic in AthkarTopic.values)
        for (final category in topic.of(categories)) category.id,
    ];
    expect(sorted.toSet(), hasLength(sorted.length));
    expect(
      {...sorted, AthkarCategory.morningId, AthkarCategory.eveningId},
      {for (final category in categories) category.id},
    );
  });

  test('saved athkar keep their order', () async {
    final athkar = SqliteAthkarRepository(
      AssetDatabases(Directory.systemTemp),
      openInMemoryUserDatabase(),
    );
    expect(await athkar.savedCategories(), isEmpty);
    await athkar.saveCategories(['ch97', 'ch1']);
    expect(await athkar.savedCategories(), ['ch97', 'ch1']);
  });
}
