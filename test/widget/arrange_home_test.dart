import 'package:ascend/features/prayer_times/domain/home_layout.dart';
import 'package:ascend/features/prayer_times/presentation/day_part_card.dart';
import 'package:ascend/features/prayer_times/presentation/day_screen.dart';
import 'package:ascend/features/prayer_times/presentation/upcoming_times.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// Moving, hiding and resizing the cards of home.
void main() {
  final times = find.byType(UpcomingTimes, skipOffstage: false);
  final day = find.byType(DayPartCard, skipOffstage: false);

  Future<TestApp> start(
    WidgetTester tester, {
    HomeLayout home = const HomeLayout(),
    AppLanguage language = AppLanguage.english,
    double scale = 1,
  }) async {
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: AppSettings(
        onboarded: true,
        place: algiers,
        home: home,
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
    final before = app.store.value.home.order;
    await drag(tester, day, times);
    expect(app.store.value.home.order, before.reversed);
    expect(tester.getTopLeft(day).dy, lessThan(tester.getTopLeft(times).dy));
    // While they are arranged, a tap opens nothing.
    await tester.tapAt(tester.getCenter(times));
    await tester.settle();
    expect(find.byType(DayScreen), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.settle();
    expect(find.text('Done'), findsNothing);
    await tester.openWholeDay();
    expect(find.byType(DayScreen), findsOneWidget);
    await tester.leave();
  });

  testWidgets('a hidden card can be brought back', (tester) async {
    final app = await start(tester);
    await tester.longPress(times);
    await tester.settle();
    await tester.tapOn(find.byTooltip('Hide Day and night'));
    expect(day, findsNothing);
    expect(app.store.value.home.hidden, {HomeCard.day});
    await tester.tapOn(find.widgetWithText(ActionChip, 'Day and night'));
    expect(day, findsOneWidget);
    expect(find.text('Hidden cards'), findsNothing);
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
    expect(day, findsOneWidget);
    await tester.leave();
  });

  testWidgets('with every card hidden there is a way back', (tester) async {
    await start(tester, home: HomeLayout(hidden: HomeCard.values.toSet()));
    await tester.tapOn(find.text('Arrange home'));
    expect(find.byType(ActionChip), findsNWidgets(HomeCard.values.length));
    await tester.leave();
  });

  testWidgets('screen readers move cards with actions', (tester) async {
    final semantics = tester.ensureSemantics();
    final app = await start(tester);
    await tester.longPress(day);
    await tester.settle();
    final node = tester.getSemantics(find.text('Day and night'));
    final isFirst = app.store.value.home.order.first == HomeCard.day;
    final action = CustomSemanticsAction(
      label: isFirst ? 'Move down' : 'Move up',
    );
    expect(
      node,
      matchesSemantics(label: 'Day and night', customActions: [action]),
    );
    tester.binding.performSemanticsAction(
      SemanticsActionEvent(
        type: SemanticsAction.customAction,
        nodeId: node.id,
        viewId: tester.view.viewId,
        arguments: CustomSemanticsAction.getIdentifier(action),
      ),
    );
    await tester.settle();
    expect(app.store.value.home.order.first == HomeCard.day, !isFirst);
    semantics.dispose();
    await tester.leave();
  });

  testWidgets('it fits in every language, also with large text', (
    tester,
  ) async {
    for (final language in AppLanguage.values) {
      for (final scale in [1.0, 2.0]) {
        await start(tester, language: language, scale: scale);
        await tester.ensureVisible(day);
        await tester.longPress(day);
        await tester.settle();
        expect(
          find.byIcon(Icons.close_outlined),
          findsNWidgets(HomeCard.values.length),
        );
        expect(tester.takeException(), isNull, reason: '$language $scale');
        await tester.leave();
      }
    }
  });

  test('an order saved by earlier versions still opens', () {
    HomeLayout read(List<String> order, [List<String> hidden = const []]) =>
        HomeLayout.fromJson({
          'order': order,
          'hidden': hidden,
          'narrow': ['dhikr'],
        });
    const former = ['date', 'times', 'quran', 'memorize', 'dhikr'];
    // Cards that were never moved take the new order.
    for (final order in [
      former,
      ['fasting', ...former],
    ]) {
      final layout = read(order, ['date', 'quran']);
      expect(layout.order, HomeCard.values);
      expect(layout.hidden, isEmpty);
    }
    // The day stood above all of them before it was a card.
    expect(read(['dhikr', 'times']).order, [HomeCard.day, HomeCard.times]);
    expect(read(['quran', 'times', 'day'], ['day']).hidden, {HomeCard.day});
  });
}
