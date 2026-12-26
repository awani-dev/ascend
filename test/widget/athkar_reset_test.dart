import 'package:ascend/app.dart';
import 'package:ascend/core/badges.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter/services.dart';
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

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<TestApp> open(
    WidgetTester tester, {
    AthkarSettings athkar = const AthkarSettings(),
  }) async {
    tester.view
      ..physicalSize = const Size(599, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = TestApp(
      now: local(zone, 2026, 3, 10, 17),
      athkar: _TwoAthkar(),
      settings: AppSettings(onboarded: true, place: algiers, athkar: athkar),
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await settle(tester);
    return app;
  }

  Future<void> close(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  String position(WidgetTester tester) =>
      tester.widget<ValuePill>(find.byType(ValuePill)).text;

  testWidgets('a tap too many can be taken back, also on the page before', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.text('Evening athkar'));
    await settle(tester);
    final undo = find.byTooltip('Undo one');
    expect(find.text('Tap anywhere to count.'), findsOneWidget);
    // While there is nothing to undo, a tap on the button counts nothing.
    await tester.tap(undo);
    await tester.tap(find.byTooltip('Previous page'));
    await settle(tester);
    expect(position(tester), '1 / 2');
    expect(find.text('Tap anywhere to count.'), findsOneWidget);

    await tester.tap(find.byType(CircularProgressIndicator));
    await settle(tester);
    expect(position(tester), '2 / 2');
    expect(find.text('Tap anywhere to count.'), findsNothing);
    await tester.tap(undo);
    await settle(tester);
    expect(position(tester), '1 / 2');
    expect(find.text('Tap anywhere to count.'), findsOneWidget);

    // Turning the page counts nothing, and leaves nothing to undo.
    await tester.tap(find.byTooltip('Next page'));
    await settle(tester);
    expect(position(tester), '2 / 2');
    await tester.tap(undo);
    await settle(tester);
    expect(position(tester), '2 / 2');
    await close(tester);
  });

  testWidgets('athkar can be counted with a keyboard', (tester) async {
    await open(tester);
    await tester.tap(find.text('Evening athkar'));
    await settle(tester);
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
    await settle(tester);
    expect(position(tester), '2 / 2');
    // The next one can be counted at once.
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settle(tester);
    expect(find.text('Done'), findsOneWidget);
    await close(tester);
  });

  testWidgets('athkar that were said make room for the counter', (
    tester,
  ) async {
    for (final resets in [true, false]) {
      await open(tester, athkar: AthkarSettings(dailyReset: resets));
      expect(find.text('Dhikr counter'), findsNothing);
      await tester.ensureVisible(find.text('Evening athkar'));
      await settle(tester);
      await tester.tap(find.text('Evening athkar'));
      await settle(tester);
      for (var i = 0; i < 2; i++) {
        expect(find.text('Done'), findsNothing);
        await tester.tap(find.byType(CircularProgressIndicator));
        await settle(tester);
      }
      expect(find.text('All done. May Allah accept it.'), findsOneWidget);
      // One tap more changes nothing and does not leave the page.
      await tester.tap(find.byType(CircularProgressIndicator));
      await settle(tester);
      expect(position(tester), '2 / 2');
      await tester.tap(find.text('Done'));
      await settle(tester);
      expect(find.byType(ValuePill), findsNothing);
      // Counts that are kept would hide the athkar for good.
      Finder onTile(String text) => find.descendant(
        of: find.byType(DhikrTile),
        matching: find.text(text),
      );
      expect(onTile('Evening athkar'), resets ? findsNothing : findsOneWidget);
      expect(onTile('Dhikr counter'), resets ? findsOneWidget : findsNothing);
      GoRouter.of(tester.element(find.byType(NavigationBar))).go('/athkar');
      await settle(tester);
      expect(find.text('Done today'), resets ? findsOneWidget : findsNothing);
      expect(
        find.text('Now is the time for these'),
        resets ? findsNothing : findsOneWidget,
      );
      await close(tester);
    }
  });

  testWidgets('the end of the athkar fits in every language with double text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(tester.view.reset);
    final problems = <String>[];
    for (final language in AppLanguage.values) {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      final app = TestApp(
        now: local(zone, 2026, 3, 10, 18),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: language),
        ),
        athkar: _TwoAthkar(),
      );
      await tester.pumpWidget(app.wrap(const AscendApp()));
      await settle(tester);
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .go('/read-athkar/evening');
      await settle(tester);
      for (var i = 0; i < 2; i++) {
        await tester.tapAt(const Offset(180, 200));
        await settle(tester);
      }
      expect(find.byType(FilledButton), findsOneWidget, reason: language.name);
      if (tester.takeException() case final error?) {
        problems.add('${language.name}: $error');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
    expect(problems, isEmpty);
  });
}
