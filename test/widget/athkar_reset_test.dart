import 'package:ascend/core/badges.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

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
  Future<List<Dhikr>> items(String categoryId) async => [
    const Dhikr(id: 1, arabic: 'أولى', repeat: 1, source: 's'),
    const Dhikr(id: 2, arabic: 'ثانية', repeat: 1, source: 's'),
    if (categoryId == AthkarCategory.afterPrayerId)
      const Dhikr(
        id: 3,
        arabic: 'ثالثة',
        repeat: 1,
        source: 's',
        prayers: {Prayer.fajr, Prayer.maghrib},
      ),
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
    final app = TestApp(
      now: local(zone, 2026, 3, 10, 18),
      athkar: _TwoAthkar(),
    );

    double done() => tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
        .value!;
    String position() => tester.widget<ValuePill>(find.byType(ValuePill)).text;

    await tester.open(app, '/read-athkar/evening', size: const Size(360, 700));
    expect(position(), '1 / 2');
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(ValuePill));
      await tester.settle(20);
    }
    expect(done(), 1);
    expect(position(), '2 / 2');

    // Maghrib and midnight belong to the same evening.
    for (final now in [
      local(zone, 2026, 3, 10, 18, 11),
      local(zone, 2026, 3, 11, 0, 1),
    ]) {
      app.clock.now = now;
      await tester.settle(20);
      expect(done(), 1);
    }

    app.clock.now = local(zone, 2026, 3, 11, 5);
    await tester.settle(20);
    expect(done(), 0);
    expect(position(), '1 / 2');

    await tester.leave();
  });

  testWidgets('athkar after prayer follow the prayer, and then home', (
    tester,
  ) async {
    Finder onTile(String text) =>
        find.descendant(of: find.byType(DhikrTile), matching: find.text(text));
    String position() => tester.widget<ValuePill>(find.byType(ValuePill)).text;
    final app = TestApp(
      now: local(zone, 2026, 3, 10, 18, 9),
      athkar: _TwoAthkar(),
    );
    await tester.start(app, size: const Size(599, 900));
    expect(onTile('Evening athkar'), findsOneWidget);

    // Maghrib, which has one more than other prayers.
    app.clock.now = local(zone, 2026, 3, 10, 18, 10);
    await tester.settle(20);
    expect(onTile('After-prayer athkar'), findsOneWidget);
    expect(onTile('Until 19:10'), findsOneWidget);
    await tester.tapOn(find.byType(DhikrTile));
    expect(position(), '1 / 3');
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(CircularProgressIndicator));
      await tester.settle(20);
    }
    expect(position(), '3 / 3');

    // Left open on the last one until Isha, which has fewer.
    app.clock.now = local(zone, 2026, 3, 10, 19, 40);
    await tester.settle(20);
    expect(position(), '1 / 2');
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byType(CircularProgressIndicator));
      await tester.settle(20);
    }
    await tester.tap(find.text('Done'));
    await tester.settle(20);
    expect(onTile('Dhikr counter'), findsOneWidget);

    // The next prayer asks again, for an hour.
    app.clock.now = local(zone, 2026, 3, 11, 12, 30);
    await tester.settle(20);
    expect(onTile('After-prayer athkar'), findsOneWidget);
    app.clock.now = local(zone, 2026, 3, 11, 13, 30);
    await tester.settle(20);
    expect(onTile('Dhikr counter'), findsOneWidget);
    await tester.leave();
  });

  Future<TestApp> open(
    WidgetTester tester, {
    AthkarSettings athkar = const AthkarSettings(),
  }) async {
    final app = TestApp(
      now: local(zone, 2026, 3, 10, 17),
      athkar: _TwoAthkar(),
      settings: AppSettings(onboarded: true, place: algiers, athkar: athkar),
    );
    await tester.start(app, size: const Size(599, 900));
    return app;
  }

  String position(WidgetTester tester) =>
      tester.widget<ValuePill>(find.byType(ValuePill)).text;

  testWidgets('a tap too many can be taken back, also on the page before', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Evening athkar'));
    await tester.settle(20);
    final undo = find.byTooltip('Undo one');
    expect(find.text('Tap anywhere to count.'), findsOneWidget);
    // While there is nothing to undo, a tap on the button counts nothing.
    await tester.tap(undo);
    await tester.tap(find.byTooltip('Previous page'));
    await tester.settle(20);
    expect(position(tester), '1 / 2');
    expect(find.text('Tap anywhere to count.'), findsOneWidget);

    await tester.tap(find.byType(CircularProgressIndicator));
    await tester.settle(20);
    expect(position(tester), '2 / 2');
    expect(find.text('Tap anywhere to count.'), findsNothing);
    await tester.tap(undo);
    await tester.settle(20);
    expect(position(tester), '1 / 2');
    expect(find.text('Tap anywhere to count.'), findsOneWidget);

    // Turning the page counts nothing, and leaves nothing to undo.
    await tester.tap(find.byTooltip('Next page'));
    await tester.settle(20);
    expect(position(tester), '2 / 2');
    await tester.tap(undo);
    await tester.settle(20);
    expect(position(tester), '2 / 2');
    await tester.leave();
  });

  testWidgets('athkar can be counted with a keyboard', (tester) async {
    await open(tester);
    await tester.tap(find.text('Evening athkar'));
    await tester.settle(20);
    final ring = find.ancestor(
      of: find.byType(CircularProgressIndicator),
      matching: find.byType(InkWell),
    );
    bool isFocused() =>
        Focus.of(tester.element(find.byType(CircularProgressIndicator)))
            .hasPrimaryFocus;
    for (var i = 0; i < 20 && !isFocused(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(ring, findsOneWidget);
    expect(isFocused(), isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.settle(20);
    expect(position(tester), '2 / 2');
    // The next one can be counted at once.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.settle(20);
    expect(find.text('Done'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('athkar that were said make room for the counter', (
    tester,
  ) async {
    for (final resets in [true, false]) {
      await open(tester, athkar: AthkarSettings(dailyReset: resets));
      expect(find.text('Dhikr counter'), findsNothing);
      await tester.ensureVisible(find.text('Evening athkar'));
      await tester.settle(20);
      await tester.tap(find.text('Evening athkar'));
      await tester.settle(20);
      for (var i = 0; i < 2; i++) {
        expect(find.text('Done'), findsNothing);
        await tester.tap(find.byType(CircularProgressIndicator));
        await tester.settle(20);
      }
      expect(find.text('All done. May Allah accept it.'), findsOneWidget);
      // One tap more changes nothing and does not leave the page.
      await tester.tap(find.byType(CircularProgressIndicator));
      await tester.settle(20);
      expect(position(tester), '2 / 2');
      await tester.tap(find.text('Done'));
      await tester.settle(20);
      expect(find.byType(ValuePill), findsNothing);
      // Counts that are kept would hide the athkar for good.
      Finder onTile(String text) => find.descendant(
        of: find.byType(DhikrTile),
        matching: find.text(text),
      );
      expect(onTile('Evening athkar'), resets ? findsNothing : findsOneWidget);
      expect(onTile('Dhikr counter'), resets ? findsOneWidget : findsNothing);
      await tester.go('/athkar');
      expect(find.text('Done today'), resets ? findsOneWidget : findsNothing);
      expect(
        find.text('Now is the time for these'),
        resets ? findsNothing : findsOneWidget,
      );
      await tester.leave();
    }
  });

  testWidgets('the end of the athkar fits in every language with double text', (
    tester,
  ) async {
    final problems = <String>[];
    for (final language in AppLanguage.values) {
      final app = TestApp(
        now: local(zone, 2026, 3, 10, 18),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: language),
        ),
        athkar: _TwoAthkar(),
      );
      await tester.open(
        app,
        '/read-athkar/evening',
        size: const Size(360, 640),
        textScale: 2,
      );
      for (var i = 0; i < 2; i++) {
        await tester.tapAt(const Offset(180, 200));
        await tester.settle(20);
      }
      expect(find.byType(FilledButton), findsOneWidget, reason: language.name);
      if (tester.takeException() case final error?) {
        problems.add('${language.name}: $error');
      }
      await tester.leave();
    }
    expect(problems, isEmpty);
  });
}
