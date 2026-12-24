import 'package:ascend/app.dart';
import 'package:ascend/core/badges.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

/// Two dhikr, and counts that are kept as in the real table.
final class _TwoAthkar implements AthkarRepository {
  final Map<String, Map<int, int>> counts = {};

  @override
  Future<List<AthkarCategory>> categories() async => const [
    AthkarCategory(
      id: AthkarCategory.eveningId,
      titleArabic: 'المساء',
      titleEnglish: 'Evening',
      count: 2,
    ),
  ];

  @override
  Future<List<Dhikr>> items(String categoryId) async => const [
    Dhikr(id: 1, arabic: 'أولى', repeat: 1, source: 's'),
    Dhikr(id: 2, arabic: 'ثانية', repeat: 1, source: 's'),
  ];

  @override
  Future<List<DhikrSearchResult>> search(String query) async => const [];

  @override
  Future<Map<int, int>> progress(String sessionKey) async => {
    ...?counts[sessionKey],
  };

  @override
  Future<void> saveProgress(String sessionKey, int dhikrId, int count) async =>
      (counts[sessionKey] ??= {})[dhikrId] = count;

  @override
  Future<void> clearProgress(String sessionKey) async =>
      counts.remove(sessionKey);

  @override
  Future<List<String>> savedCategories() async => const [];

  @override
  Future<void> saveCategories(List<String> ids) async {}
}

void main() {
  const zone = 'Africa/Algiers';
  setUpAll(initializeDateFormatting);

  testWidgets('evening athkar left open begin again after the night', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = TestApp(
      now: local(zone, 2026, 3, 10, 18),
      athkar: _TwoAthkar(),
    );
    Future<void> settle() async {
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    double done() => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;
    String position() => tester.widget<ValuePill>(find.byType(ValuePill)).text;

    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle();
    GoRouter.of(tester.element(find.byType(NavigationBar)))
        .go('/read-athkar/evening');
    await settle();
    expect(position(), '1 / 2');
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(ValuePill));
      await settle();
    }
    expect(done(), 1);
    expect(position(), '2 / 2');

    // Maghrib and midnight belong to the same evening.
    for (final now in [
      local(zone, 2026, 3, 10, 18, 11),
      local(zone, 2026, 3, 11, 0, 1),
    ]) {
      app.clock.now = now;
      await settle();
      expect(done(), 1);
    }

    app.clock.now = local(zone, 2026, 3, 11, 5);
    await settle();
    expect(done(), 0);
    expect(position(), '1 / 2');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
