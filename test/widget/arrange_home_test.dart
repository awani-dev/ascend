import 'package:ascend/features/athkar/presentation/athkar_reader_screen.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_card.dart';
import 'package:ascend/features/prayer_times/domain/home_layout.dart';
import 'package:ascend/features/prayer_times/presentation/home_cards.dart';
import 'package:ascend/features/prayer_times/presentation/upcoming_times.dart';
import 'package:ascend/features/quran/presentation/continue_button.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/zad/presentation/memorize_tile.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// Moving, hiding and resizing the cards of home.
void main() {
  final times = find.byType(UpcomingTimes, skipOffstage: false);
  final quran = find.byType(ContinueReadingButton, skipOffstage: false);
  final memorize = find.byType(MemorizeTile, skipOffstage: false);
  final dhikr = find.byType(DhikrTile, skipOffstage: false);

  Future<TestApp> start(
    WidgetTester tester, {
    HomeLayout home = const HomeLayout(),
    AppLanguage language = AppLanguage.english,
    double scale = 1,
    FastingSettings fasting = const FastingSettings(),
  }) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: AppSettings(
        onboarded: true,
        place: algiers,
        home: home,
        fasting: fasting,
        display: DisplaySettings(language: language),
      ),
    );
    await tester.start(app, textScale: scale);
    return app;
  }

  /// Holds the middle of [card] and drags it to the middle of [target].
  Future<void> drag(WidgetTester tester, Finder card, Finder target) async {
    final to = tester.getCenter(target);
    final hand = await tester.startGesture(tester.getCenter(card));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.pump();
    for (var i = 1; i <= 5; i++) {
      await hand.moveTo(Offset.lerp(tester.getCenter(card), to, i / 5)!);
      await tester.pump(const Duration(milliseconds: 60));
    }
    await hand.up();
    await tester.settle();
  }

  testWidgets('a held card can be dragged to another place, which is kept', (
    tester,
  ) async {
    final app = await start(tester);
    await drag(tester, dhikr, times);
    expect(app.store.value.home.order.take(3), [
      HomeCard.dhikr,
      HomeCard.times,
      HomeCard.fasting,
    ]);
    expect(tester.getTopLeft(dhikr).dy, lessThan(tester.getTopLeft(times).dy));
    // While they are arranged, a tap opens nothing.
    await tester.tapAt(tester.getCenter(dhikr));
    await tester.settle();
    expect(find.byType(AthkarReaderScreen), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.settle();
    expect(find.text('Done'), findsNothing);
    await tester.tapOn(dhikr);
    expect(find.byType(AthkarReaderScreen), findsOneWidget);
    await tester.leave();
  });

  testWidgets('a card leaves its row for another one', (tester) async {
    final app = await start(tester);
    await drag(tester, quran, dhikr);
    expect(app.store.value.home.order[1], HomeCard.quran);
    expect(tester.getTopLeft(quran).dy, lessThan(tester.getTopLeft(dhikr).dy));
    // Alone it fills the row once everything is in its place.
    expect(tester.getSize(quran).width, lessThan(200));
    await tester.tap(find.text('Done'));
    await tester.settle();
    expect(tester.getSize(quran).width, tester.getSize(dhikr).width);
    expect(tester.getSize(memorize).width, tester.getSize(dhikr).width);
    await tester.leave();
  });

  testWidgets('a hidden card can be brought back', (tester) async {
    final app = await start(
      tester,
      fasting: const FastingSettings(plan: FastingPlan(days: {})),
    );
    await tester.longPress(times);
    await tester.settle();
    for (final name in ['Dhikr counter', 'Memorize']) {
      await tester.tapOn(find.byTooltip('Hide $name'));
    }
    expect(dhikr, findsNothing);
    expect(memorize, findsNothing);
    expect(app.store.value.home.hidden, {HomeCard.dhikr});
    // The same choice as "Show on home" in the Zad settings.
    expect(app.store.value.zad.isOnHome, isFalse);
    for (final name in ['Dhikr counter', 'Memorize']) {
      await tester.tapOn(find.widgetWithText(ActionChip, name));
    }
    expect(dhikr, findsOneWidget);
    expect(memorize, findsOneWidget);
    // The fast has a card of its own once home asks about it.
    expect(app.store.value.fasting.askOnHome, isFalse);
    await tester.tapOn(find.widgetWithText(ActionChip, 'Fasting'));
    expect(app.store.value.fasting.askOnHome, isTrue);
    expect(find.byType(FastingCard), findsOneWidget);
    expect(find.text('Hidden cards'), findsNothing);
    await tester.leave();
  });

  testWidgets('the card of the fast can be moved and hidden', (tester) async {
    final app = await start(
      tester,
      fasting: const FastingSettings(
        askOnHome: true,
        plan: FastingPlan(days: {}),
      ),
    );
    final fast = find.byType(FastingCard);
    expect(tester.getSize(fast).width, tester.getSize(dhikr).width);
    expect(
      tester.getTopLeft(fast).dy,
      greaterThan(tester.getTopLeft(dhikr).dy),
    );
    await drag(tester, fast, dhikr);
    expect(tester.getTopLeft(fast).dy, lessThan(tester.getTopLeft(dhikr).dy));
    await tester.tapOn(find.byTooltip('Hide Fasting'));
    expect(fast, findsNothing);
    // To be asked again brings it back.
    await tester.tap(find.text('Done'));
    await tester.settle();
    await tester.go('/section/fasting');
    await tester.tapOn(find.text('Ask if I am fasting'));
    await tester.tapOn(find.text('Ask if I am fasting'));
    expect(app.store.value.home.hidden, isEmpty);
    await tester.leave();
  });

  testWidgets('small cards can have half of the width or all of it', (
    tester,
  ) async {
    await start(tester);
    final whole = tester.getSize(dhikr).width;
    await tester.longPress(dhikr);
    await tester.settle();
    // The times and the fast always need it all.
    expect(find.byTooltip('Full width'), findsNWidgets(2));
    expect(find.byTooltip('Half width'), findsOneWidget);
    await tester.tapOn(find.byTooltip('Full width').first);
    expect(tester.getSize(quran).width, whole);
    await tester.tapOn(find.byTooltip('Hide Fasting'));
    await tester.tapOn(find.byTooltip('Half width').last);
    await tester.tapOn(find.byTooltip('Half width'));
    expect(tester.getSize(dhikr).width, tester.getSize(quran).width);
    expect(tester.getTopLeft(dhikr).dy, tester.getTopLeft(quran).dy);
    await tester.leave();
  });

  testWidgets('the settings lead there, and back leaves it', (tester) async {
    await start(tester);
    await tester.go('/section/appearance');
    await tester.tapOn(find.text('Arrange home'));
    expect(find.text('Done'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.text('Done'), findsNothing);
    expect(dhikr, findsOneWidget);
    await tester.leave();
  });

  testWidgets('with every card hidden there is a way back', (tester) async {
    await start(tester, home: HomeLayout(hidden: HomeCard.values.toSet()));
    await tester.longPress(memorize);
    await tester.settle();
    await tester.tapOn(find.byTooltip('Hide Memorize'));
    await tester.tap(find.text('Done'));
    await tester.settle();
    await tester.tapOn(find.text('Arrange home'));
    expect(find.byType(ActionChip), findsNWidgets(HomeCard.values.length));
    await tester.leave();
  });

  testWidgets('screen readers move cards with actions', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await start(tester);
    await tester.longPress(dhikr);
    await tester.settle();
    final node = tester.getSemantics(find.text('Dhikr counter'));
    expect(
      node,
      matchesSemantics(
        label: 'Dhikr counter',
        customActions: const [
          CustomSemanticsAction(label: 'Move up'),
          CustomSemanticsAction(label: 'Move down'),
        ],
      ),
    );
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.customAction,
        nodeId: node.id,
        viewId: tester.view.viewId,
        arguments: CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Move down'),
        ),
      ),
    );
    await tester.settle();
    expect(app.store.value.home.order[2], HomeCard.dhikr);
    semantics.dispose();
    await tester.leave();
  });

  testWidgets('it fits in every language, also with large text', (
    tester,
  ) async {
    for (final language in AppLanguage.values) {
      for (final scale in [1.0, 2.0]) {
        await start(tester, language: language, scale: scale);
        await tester.ensureVisible(dhikr);
        await tester.longPress(dhikr);
        await tester.settle();
        expect(find.byIcon(Icons.close_outlined), findsNWidgets(5));
        expect(tester.takeException(), isNull, reason: '$language $scale');
        await tester.leave();
      }
    }
  });

  test('a card that is not in saved settings yet comes last, but the fast '
      'first', () {
    final json = const HomeLayout().toJson()..['order'] = ['dhikr', 'date'];
    expect(HomeLayout.fromJson(json).order, [
      HomeCard.fasting,
      HomeCard.dhikr,
      HomeCard.times,
      HomeCard.quran,
      HomeCard.memorize,
    ]);
  });

  test('cards that were never moved take the new order', () {
    const former = ['date', 'times', 'quran', 'memorize', 'dhikr'];
    for (final order in [
      former,
      ['fasting', ...former],
    ]) {
      final json = const HomeLayout().toJson()
        ..['order'] = order
        ..['hidden'] = ['date', 'quran'];
      final layout = HomeLayout.fromJson(json);
      expect(layout.order, HomeCard.values);
      expect(layout.hidden, {HomeCard.quran});
    }
  });
}
