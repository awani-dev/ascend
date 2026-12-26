import 'dart:ui' show Tristate;

import 'package:ascend/app.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

// Thursday 7 May 2026, outside Ramadan. The White Days of this month have
// passed.
const _zone = 'Africa/Algiers';

extension on WidgetTester {
  /// The countdown ticks for ever, so `pumpAndSettle` would never return.
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> start(TestApp app, {Size size = const Size(412, 915)}) async {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(app.wrap(const AscendApp()));
    await settle();
  }

  Future<void> stop() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 1));
  }
}

void main() {
  TestApp app({FastingPlan plan = const FastingPlan()}) => TestApp(
    now: local(_zone, 2026, 5, 7, 13),
    settings: AppSettings(
      onboarded: true,
      place: algiers,
      fasting: FastingSettings(plan: plan),
    ),
  );

  Future<void> openPlan(WidgetTester tester) async {
    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/fasting');
    await tester.settle();
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.settle();
    await tester.tap(target);
    await tester.settle();
  }

  testWidgets('Mondays, Thursdays, White Days and one more day combine', (
    tester,
  ) async {
    final a = app();
    await tester.start(a, size: const Size(400, 900));
    await openPlan(tester);
    await tap(tester, find.text('Mondays and Thursdays'));
    await tap(tester, find.text('White Days'));
    expect(find.textContaining('Next fast: Today'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel(RegExp('^Tuesday, May 12, 2026')));
    final plan = a.store.value.fasting.plan;
    expect(plan.weekdays, FastingPlan.mondayThursday);
    expect(plan.days, {FastDay.ramadan, FastDay.whiteDays});
    expect(plan.changes, {CivilDate(2026, 5, 12): true});
    // The reminders follow at once.
    expect(
      a.scheduler.plans.last.reminders.map((r) => r.id),
      containsAll([
        '2026-05-11|fasting|suhoor45',
        '2026-05-12|fasting|suhoor45',
        '2026-05-14|fasting|iftar15',
      ]),
    );
    await tap(tester, find.text('Undo changes to single days'));
    expect(a.store.value.fasting.plan.changes, isEmpty);
    await tester.stop();
  });

  testWidgets('one weekday alone, a warning for Friday, and every other day', (
    tester,
  ) async {
    final a = app();
    await tester.start(a, size: const Size(400, 900));
    await openPlan(tester);
    const hint = 'A Friday is fasted with the day before or after it.';
    await tap(tester, find.widgetWithText(FilterChip, 'Fri'));
    expect(find.textContaining(hint), findsOneWidget);
    await tap(tester, find.widgetWithText(FilterChip, 'Sat'));
    expect(find.textContaining(hint), findsNothing);
    await tap(tester, find.text('Fast of Dawud'));
    expect(a.store.value.fasting.plan.everyOtherDay, CivilDate(2026, 5, 8));
    await tap(
      tester,
      find.descendant(
        of: find.byType(SegmentedButton<bool>),
        matching: find.text('Today'),
      ),
    );
    expect(a.store.value.fasting.plan.everyOtherDay, CivilDate(2026, 5, 7));
    await tester.stop();
  });

  testWidgets('Eid and days that have passed cannot be chosen', (tester) async {
    await tester.start(app(), size: const Size(400, 900));
    await openPlan(tester);
    // 27 May 2026 is 10 Dhu al-Hijjah 1447.
    for (final day in ['May 6', 'May 27']) {
      final cell = find.bySemanticsLabel(RegExp(', $day, 2026'));
      await tester.ensureVisible(cell);
      expect(
        tester.getSemantics(cell).flagsCollection.isEnabled,
        Tristate.isFalse,
        reason: day,
      );
    }
    await tester.stop();
  });

  testWidgets('a planned day counts down on home without asking', (
    tester,
  ) async {
    await tester.start(
      app(plan: const FastingPlan(weekdays: {DateTime.thursday})),
    );
    expect(find.text('Fasting today?'), findsNothing);
    expect(find.textContaining('Iftar in'), findsOneWidget);
    // A tap still leads to the question.
    await tester.tap(find.textContaining('Iftar in'));
    await tester.settle();
    await tester.tap(find.text('No'));
    await tester.settle();
    expect(find.text('Not fasting'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('iftar appears at Fajr, and at night the answer can change', (
    tester,
  ) async {
    final a = app(plan: const FastingPlan(weekdays: {DateTime.thursday}));
    a.clock.now = local(_zone, 2026, 5, 7, 4, 59);
    await tester.start(a);
    expect(find.textContaining('Iftar in'), findsNothing);
    await tester.tap(find.text('Fasting'));
    await tester.settle();
    await tester.tap(find.text('No'));
    await tester.settle();
    await tester.tap(find.text('Not fasting'));
    await tester.settle();
    await tester.tap(find.text('Yes'));
    await tester.settle();
    expect(find.text('Fasting'), findsOneWidget);
    expect(find.textContaining('Iftar in'), findsNothing);

    a.clock.now = local(_zone, 2026, 5, 7, 5);
    await tester.pump(const Duration(seconds: 1));
    await tester.settle();
    expect(find.text('Iftar in 13 h 10 min'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('home does not ask unless the user wants that', (tester) async {
    await tester.start(app());
    expect(find.text('Fasting today?'), findsNothing);
    expect(find.textContaining('Iftar in'), findsNothing);
    await tester.stop();
  });

  testWidgets('one tap leads back to the current month', (tester) async {
    await tester.start(app(), size: const Size(400, 900));
    await openPlan(tester);
    expect(find.byIcon(Icons.today_outlined), findsNothing);
    await tap(tester, find.byTooltip('Next month'));
    await tap(tester, find.byTooltip('Next month'));
    expect(find.text('July 2026'), findsOneWidget);
    await tap(tester, find.byIcon(Icons.today_outlined));
    expect(find.text('May 2026'), findsOneWidget);
    expect(find.byIcon(Icons.today_outlined), findsNothing);
    await tester.stop();
  });

  testWidgets('the calendar marks the days that are fasted', (tester) async {
    final semantics = tester.ensureSemantics();
    final a = app(
      plan: FastingPlan(
        days: const {FastDay.arafah},
        weekdays: const {DateTime.thursday},
        changes: {CivilDate(2026, 5, 21): false},
      ),
    );
    await tester.start(a);
    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/calendar');
    await tester.settle();
    // Thursdays are, except the one left out. So is the day of Arafah.
    for (final (date, isFasted) in [
      ('Thursday, May 14, 2026', true),
      ('Thursday, May 21, 2026', false),
      ('Friday, May 15, 2026', false),
      ('Tuesday, May 26, 2026', true),
      ('Wednesday, May 27, 2026', false),
    ]) {
      expect(
        find.bySemanticsLabel(RegExp('^$date.*, Fasting')),
        isFasted ? findsOneWidget : findsNothing,
        reason: date,
      );
    }
    // The marks of the month are explained below it.
    expect(find.text('Fasting'), findsOneWidget);
    expect(find.text('White Days'), findsOneWidget);
    await tester.stop();
    semantics.dispose();
  });

  testWidgets('an answer changes the mark of today', (tester) async {
    final semantics = tester.ensureSemantics();
    final a = app(plan: const FastingPlan(weekdays: {DateTime.thursday}));
    await tester.start(a);
    await tester.tap(find.textContaining('Iftar in'));
    await tester.settle();
    await tester.tap(find.text('No'));
    await tester.settle();
    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/calendar');
    await tester.settle();
    expect(
      find.bySemanticsLabel(RegExp('^Thursday, May 7, 2026.*, Fasting')),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel(RegExp('^Thursday, May 14, 2026.*, Fasting')),
      findsOneWidget,
    );
    await tester.stop();
    semantics.dispose();
  });

  testWidgets('on Eid home says so and asks nothing', (tester) async {
    // 10 Dhu al-Hijjah 1447.
    final a = TestApp(now: local(_zone, 2026, 5, 27, 13));
    await tester.start(a);
    expect(find.text('Fasting today?'), findsNothing);
    expect(find.text('No fasting on this day'), findsOneWidget);
    await tester.stop();
  });
}
