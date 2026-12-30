import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_card.dart';
import 'package:ascend/features/hijri/presentation/calendar_screen.dart';
import 'package:ascend/features/hijri/presentation/hijri_date_card.dart';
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
  final date = find.byType(HijriDateCard, skipOffstage: false);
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
    await drag(tester, times, date);
    expect(app.store.value.home.order.take(3), [
      HomeCard.fasting,
      HomeCard.times,
      HomeCard.date,
    ]);
    expect(tester.getTopLeft(times).dy, lessThan(tester.getTopLeft(date).dy));
    // While they are arranged, a tap opens nothing.
    await tester.tapAt(tester.getCenter(date));
    await tester.settle();
    expect(find.byType(CalendarScreen), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.settle();
    expect(find.text('Done'), findsNothing);
    await tester.tapOn(date);
    expect(find.byType(CalendarScreen), findsOneWidget);
    await tester.leave();
  });

  testWidgets('a card leaves its row for another one', (tester) async {
    final app = await start(tester);
    await drag(tester, quran, date);
    expect(app.store.value.home.order[1], HomeCard.quran);
    expect(tester.getTopLeft(quran).dy, lessThan(tester.getTopLeft(date).dy));
    // Alone it fills the row once everything is in its place.
    expect(tester.getSize(quran).width, lessThan(200));
    await tester.tap(find.text('Done'));
    await tester.settle();
    expect(tester.getSize(quran).width, tester.getSize(date).width);
    expect(tester.getSize(memorize).width, tester.getSize(date).width);
    await tester.leave();
  });

  testWidgets('a hidden card can be brought back', (tester) async {
    final app = await start(
      tester,
      fasting: const FastingSettings(plan: FastingPlan(days: {})),
    );
    await tester.longPress(date);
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
    expect(tester.getSize(fast), tester.getSize(date));
    expect(tester.getTopLeft(fast).dy, lessThan(tester.getTopLeft(date).dy));
    await drag(tester, fast, date);
    expect(tester.getTopLeft(fast).dy, greaterThan(tester.getTopLeft(date).dy));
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
    final whole = tester.getSize(date).width;
    await tester.longPress(date);
    await tester.settle();
    // The date and the times always need it all.
    expect(find.byTooltip('Full width'), findsNWidgets(2));
    expect(find.byTooltip('Half width'), findsOneWidget);
    await tester.tapOn(find.byTooltip('Full width').first);
    expect(tester.getSize(quran).width, whole);
    await tester.tapOn(find.byTooltip('Half width').last);
    expect(tester.getSize(dhikr).width, tester.getSize(memorize).width);
    expect(tester.getTopLeft(dhikr).dy, tester.getTopLeft(memorize).dy);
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
    expect(date, findsOneWidget);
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
    await tester.longPress(date);
    await tester.settle();
    final node = tester.getSemantics(find.text('Hijri date'));
    expect(
      node,
      matchesSemantics(
        label: 'Hijri date',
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
    expect(app.store.value.home.order[1], HomeCard.times);
    semantics.dispose();
    await tester.leave();
  });

  testWidgets('it fits in every language, also with large text', (
    tester,
  ) async {
    for (final language in AppLanguage.values) {
      for (final scale in [1.0, 2.0]) {
        await start(tester, language: language, scale: scale);
        await tester.ensureVisible(date);
        await tester.longPress(date);
        await tester.settle();
        expect(find.byIcon(Icons.close_outlined), findsNWidgets(6));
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
      HomeCard.date,
      HomeCard.times,
      HomeCard.quran,
      HomeCard.memorize,
    ]);
  });
}
