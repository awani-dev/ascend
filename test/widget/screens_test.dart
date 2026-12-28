import 'dart:async';

import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_order.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/alarms/presentation/alarm_details_editor.dart';
import 'package:ascend/features/alarms/presentation/alarm_repeat_editor.dart';
import 'package:ascend/features/alarms/presentation/alarm_time_editor.dart';
import 'package:ascend/features/alarms/presentation/choice_grid.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:ascend/features/athkar/domain/tasbeeh_list.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/fasting/presentation/fasting_question.dart';
import 'package:ascend/features/hijri/presentation/calendar_screen.dart';
import 'package:ascend/features/hijri/presentation/hijri_date_card.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/notification_settings_view.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/presentation/day_screen.dart';
import 'package:ascend/features/prayer_times/presentation/upcoming_times.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

const _zone = 'Africa/Algiers';

extension on WidgetTester {
  Future<void> openTab(String label) async {
    await tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await settle();
  }
}

void main() {
  // A tap that misses its target would leave a screen untested.
  WidgetController.hitTestWarningShouldBeFatal = true;

  setUpAll(initializeDateFormatting);

  // 10 March 2026 is a Tuesday; times are fixed (Asr 15:45, Maghrib 18:10).
  TestApp app({
    AppSettings settings = const AppSettings(
      onboarded: true,
      place: algiers,
      // This day is in Ramadan, so a plan with it would not ask.
      fasting: FastingSettings(askOnHome: true, plan: FastingPlan(days: {})),
    ),
    int hour = 13,
    int minute = 0,
  }) =>
      TestApp(now: local(_zone, 2026, 3, 10, hour, minute), settings: settings);

  group('home', () {
    testWidgets('shows the next prayer, countdown and today', (tester) async {
      final a = app();
      await tester.start(a);
      expect(find.text('Algiers'), findsOneWidget);
      expect(find.textContaining('2:45:00'), findsOneWidget);
      await tester.openWholeDay();
      for (final time in ['05:00', '12:30', '18:10', '19:40']) {
        expect(find.textContaining(time), findsWidgets, reason: time);
      }
      await tester.goBack();
      a.clock.now = a.clock.now.add(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('2:44:59'), findsOneWidget);
      await tester.leave();
    });

    testWidgets('the Hijri date flips while the screen is open', (
      tester,
    ) async {
      final a = app(hour: 18, minute: 9);
      await tester.start(a);
      expect(find.textContaining('21 Ramadan 1447'), findsOneWidget);
      a.clock.now = local(_zone, 2026, 3, 10, 18, 10);
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(find.textContaining('22 Ramadan 1447'), findsOneWidget);
      await tester.leave();
    });

    testWidgets('without a location it asks for one', (tester) async {
      await tester.start(app(settings: const AppSettings(onboarded: true)));
      expect(
        find.text('Choose your location to see prayer times.'),
        findsOneWidget,
      );
      await tester.leave();
    });
  });

  group('fasting', () {
    testWidgets('one tap answers, then it counts down to Maghrib', (
      tester,
    ) async {
      final a = app(hour: 17);
      await tester.start(a);
      expect(find.text('Fasting today?'), findsOneWidget);
      await tester.tap(find.text('Yes'));
      await tester.settle();
      expect(find.text('Iftar in 1 h 10 min'), findsOneWidget);
      a.clock.now = a.clock.now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Iftar in 1 h 9 min'), findsOneWidget);
      expect((await a.services.fasting.latest())?.fasting, isTrue);

      a.clock.now = local(_zone, 2026, 3, 10, 18, 10);
      await tester.pump(const Duration(seconds: 1));
      await tester.settle();
      expect(find.text('Fast completed'), findsOneWidget);
      await tester.leave();
    });

    testWidgets('no leaves a small way back, and yes can be undone', (
      tester,
    ) async {
      final a = app();
      await tester.start(a);
      await tester.tap(find.text('No'));
      await tester.settle();
      expect(find.text('Fasting today?'), findsNothing);
      await tester.tap(find.text('Not fasting'));
      await tester.settle();
      await tester.tap(find.text('Yes'));
      await tester.settle();
      expect(find.text('Iftar in 5 h 10 min'), findsOneWidget);
      await tester.tap(find.text('Iftar in 5 h 10 min'));
      await tester.settle();
      await tester.tap(find.text('No'));
      await tester.settle();
      expect(find.text('Not fasting'), findsOneWidget);
      expect((await a.services.fasting.latest())?.fasting, isFalse);
      await tester.leave();
    });
  });

  testWidgets('the status bar leaves when scrolling down, without a jump', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 40);
    tester.view.viewPadding = const FakeViewPadding(top: 40);
    addTearDown(tester.view.reset);
    final a = app();
    await tester.start(a, size: const Size(412, 700));
    final router = GoRouter.of(tester.element(find.byType(NavigationBar)));
    for (final (path, anchor) in [
      ('/', 'Asr'),
      ('/section/appearance', 'Accent color'),
    ]) {
      router.go(path);
      await tester.settle();
      if (path == '/') await tester.openWholeDay();
      final page = find.byType(Scrollable).hitTestable().first;
      await tester.drag(page, const Offset(0, -200));
      await tester.settle();
      expect(a.device.statusBarVisible, isFalse, reason: path);
      // The system now reports no bar. The page stays where it was.
      final before = tester.getTopLeft(find.text(anchor).first);
      tester.view.padding = FakeViewPadding.zero;
      tester.view.viewPadding = FakeViewPadding.zero;
      await tester.settle();
      expect(tester.getTopLeft(find.text(anchor).first), before, reason: path);
      await tester.drag(page, const Offset(0, 60));
      await tester.settle();
      expect(a.device.statusBarVisible, isTrue, reason: path);
      tester.view.padding = const FakeViewPadding(top: 40);
      tester.view.viewPadding = const FakeViewPadding(top: 40);
      await tester.drag(page, const Offset(0, -60));
      await tester.settle();
      expect(a.device.statusBarVisible, isFalse, reason: path);
    }
    // Another page starts with the bar, and keeps it if it cannot scroll.
    tester.view.physicalSize = const Size(412, 915);
    router.go('/section/data');
    await tester.settle();
    expect(a.device.statusBarVisible, isTrue);
    await tester.drag(
      find.byType(Scrollable).hitTestable().first,
      const Offset(0, -200),
    );
    await tester.settle();
    expect(a.device.statusBarVisible, isTrue);
    await tester.leave();
  });

  testWidgets('the top bar scrolls away with the page', (tester) async {
    await tester.start(app(), size: const Size(412, 460));
    final before = tester.getTopLeft(find.text('Algiers')).dy;
    await tester.drag(
      find.byType(Scrollable).first,
      const Offset(0, -250),
      warnIfMissed: false,
    );
    await tester.settle();
    expect(tester.getTopLeft(find.text('Algiers')).dy, lessThan(before - 200));
    await tester.openTab('Settings');
    final title = find.descendant(
      of: find.byType(SliverAppBar),
      matching: find.text('Settings'),
    );
    expect(title.hitTestable(), findsOneWidget);
    await tester.drag(find.text('Location'), const Offset(0, -300));
    await tester.settle();
    expect(title.hitTestable(), findsNothing);
    await tester.leave();
  });

  testWidgets('tasbeeh opens from home and goes on with the last text', (
    tester,
  ) async {
    final a = app(hour: 14);
    await tester.start(a);
    final ring = find.byKey(const ValueKey('tasbeeh-tap'));
    // Home shows the progress; counting is on the page behind it.
    expect(ring, findsNothing);
    final card = find.textContaining('Dhikr counter');
    await tester.ensureVisible(card);
    await tester.settle();
    final router = GoRouter.of(tester.element(card));
    await tester.tap(card);
    await tester.settle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(ring);
      await tester.settle();
    }
    expect(find.textContaining('Today: 3'), findsOneWidget);
    router.pop();
    await tester.settle();
    expect((await a.services.tasbeeh.load())?.of(tasbeehList.first), 3);

    // Counting another text elsewhere makes it the one home opens.
    final other = tasbeehList[3];
    unawaited(router.push('/tasbeeh/${other.id}'));
    await tester.settle();
    await tester.tap(ring);
    await tester.settle();
    router.pop();
    await tester.settle();
    await tester.tap(card);
    await tester.settle();
    expect(find.text(other.steps.first.arabic), findsOneWidget);
    expect(find.textContaining('Today: 1'), findsOneWidget);
    expect((await a.services.tasbeeh.load())?.last, other.id);
    await tester.leave();
  });

  testWidgets('the moon opens from the calendar and shows any night', (
    tester,
  ) async {
    await tester.start(app());
    // The last quarter is on 11 March 2026.
    await tester.tap(find.byTooltip('Calendar'));
    await tester.settle();
    await tester.tap(find.textContaining('Waning gibbous'));
    await tester.settle();
    expect(find.textContaining('Tomorrow'), findsOneWidget);
    expect(find.text('Ramadan'), findsOneWidget);
    await tester.ensureVisible(find.text('22'));
    await tester.settle();
    await tester.tap(find.text('22'));
    await tester.settle();
    // Once as the chosen night, once in the list.
    expect(find.text('Last quarter'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Next month'));
    await tester.settle();
    expect(find.text('Shawwal'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('every prayer has a bell, and a passed one is for tomorrow', (
    tester,
  ) async {
    final a = app();
    await tester.start(a);
    await tester.openWholeDay();
    // Fajr and Dhuhr have passed at 13:00; sunrise has no reminder.
    expect(
      find.byWidgetPredicate((w) => w is DrawnIcon && w.glyph == Glyph.bell),
      findsNWidgets(5),
    );
    await tester.ensureVisible(find.byTooltip('Fajr · Sound · Tomorrow'));
    await tester.settle();
    await tester.tap(find.byTooltip('Fajr · Sound · Tomorrow'));
    await tester.settle();
    expect(
      find.textContaining('Fajr · Vibrate only · Tomorrow\nFor this day only'),
      findsOneWidget,
    );
    expect(a.store.value.notifications.bells, {
      '2026-03-11|fajr': BellMode.vibrate,
    });
    await tester.ensureVisible(find.byTooltip('Asr · Sound · Today'));
    await tester.settle();
    await tester.tap(find.byTooltip('Asr · Sound · Today'));
    await tester.settle();
    expect(a.store.value.notifications.bells, {
      '2026-03-11|fajr': BellMode.vibrate,
      '2026-03-10|asr': BellMode.vibrate,
    });
    await tester.ensureVisible(find.byTooltip('Next day'));
    await tester.settle();
    await tester.tap(find.byTooltip('Next day'));
    await tester.settle();
    expect(find.byTooltip('Fajr · Vibrate only · Tomorrow'), findsOneWidget);
    await tester.leave();
  });
  testWidgets('a holiday in the calendar opens its month', (tester) async {
    await tester.start(app());
    await tester.tap(find.byTooltip('Calendar'));
    await tester.settle();
    expect(find.text('March 2026'), findsOneWidget);
    expect(find.text('Next holidays'), findsOneWidget);
    expect(find.text('Mawlid'), findsNothing);
    expect(find.text('In 10 days'), findsOneWidget);
    await tester.ensureVisible(find.text('Start of Ramadan'));
    await tester.settle();
    await tester.tap(find.text('Start of Ramadan'));
    await tester.settle();
    expect(find.text('February 2027'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('holidays are there on the first frame of the calendar', (
    tester,
  ) async {
    await tester.start(app());
    await tester.tap(find.byTooltip('Calendar'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Next holidays'), findsOneWidget);
    expect(find.text('In 10 days'), findsOneWidget);
    // Nothing of their own fades or slides them in.
    expect(
      find.ancestor(
        of: find.text('In 10 days'),
        matching: find.byType(Entrance),
      ),
      findsNothing,
    );
    await tester.leave();
  });

  testWidgets('the athkar sample follows the text size', (tester) async {
    final a = app();
    await tester.start(a);
    await tester.go('/section/appearance');
    double shown() => tester
        .widget<Text>(find.byKey(const ValueKey('athkar-sample')))
        .style!
        .fontSize!;
    expect(shown(), 26);
    // Text size comes before thickness and speed.
    final slider = find.byType(Slider).first;
    await tester.ensureVisible(slider);
    await tester.settle();
    await tester.drag(slider, const Offset(60, 0));
    await tester.settle();
    expect(shown(), greaterThan(30));
    expect(a.store.value.appearance.athkarFontSize, shown());

    // One step at a time, then back to the default.
    final before = shown();
    await tester.tap(find.byTooltip('Decrease Text size'));
    await tester.settle();
    expect(shown(), before - 1);
    await tester.tapOn(find.byTooltip('Reset Text size to default'));
    expect(shown(), 26);
    expect(
      find.byTooltip('Reset Text size to default').hitTestable(),
      findsNothing,
    );
    await tester.leave();
  });

  testWidgets('the app icon is chosen by shape and by colour', (tester) async {
    final a = app();
    await tester.start(a);
    await tester.go('/section/appearance');
    await tester.scrollUntilVisible(
      find.byTooltip('Cobalt'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byTooltip('Cobalt'));
    await tester.settle();
    bool isChosen(Finder choice) =>
        tester.getSemantics(choice).flagsCollection.isSelected.toBoolOrNull()!;
    expect(isChosen(find.text('Dome')), isTrue);
    expect(isChosen(find.byTooltip('Black')), isTrue);
    await tester.tap(find.byTooltip('Cobalt'));
    await tester.settle();
    await tester.ensureVisible(find.text('Star'));
    await tester.settle();
    await tester.tap(find.text('Star'));
    await tester.settle();
    expect(
      a.device.icon,
      const AppIcon(AppIconShape.star, AppIconColor.cobalt),
    );
    expect(isChosen(find.text('Star')), isTrue);
    expect(isChosen(find.text('Dome')), isFalse);
    expect(isChosen(find.byTooltip('Cobalt')), isTrue);
    expect(isChosen(find.byTooltip('Black')), isFalse);
    await tester.leave();
  });

  testWidgets('a picked font shows in the sample and is saved', (tester) async {
    final a = app();
    await tester.start(a);
    await tester.go('/section/appearance');
    await tester.ensureVisible(find.text('Arabic font'));
    await tester.settle();
    await tester.tap(find.text('Arabic font'));
    await tester.settle();
    await tester.tap(find.text('Scheherazade New'));
    await tester.settle();
    final style = tester
        .widget<Text>(find.byKey(const ValueKey('athkar-sample')))
        .style!;
    expect(style.fontFamily, 'ScheherazadeNew');
    expect(style.fontFamilyFallback, ['Amiri']);
    expect(a.store.value.appearance.arabicFont, ArabicFont.scheherazade);
    await tester.leave();
  });

  testWidgets('tasbeeh switches by swipe or by name, each with its own count', (
    tester,
  ) async {
    final a = app();
    await tester.start(a);
    unawaited(
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .push('/tasbeeh/subhanWaBihamdih'),
    );
    await tester.settle();
    final ring = find.byKey(const ValueKey('tasbeeh-tap'));
    await tester.tap(ring);
    await tester.settle();
    expect(a.device.pulses.last.$1, HapticCue.count);
    // Pulses are spaced in real time.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 80)),
    );

    final words = find.text(tasbeehList[1].steps.first.meaning.en);
    await tester.drag(ring, const Offset(-300, 0));
    await tester.settle();
    expect(words, findsOneWidget);
    expect(a.device.pulses.last.$1, HapticCue.change);
    expect(find.textContaining('Today: 0'), findsOneWidget);
    // The words count too.
    await tester.tap(words);
    await tester.settle();
    expect(find.textContaining('Today: 1'), findsOneWidget);

    await tester.tap(find.byTooltip('Choose another dhikr'));
    await tester.settle();
    await tester.tap(find.text('Subhan Allah'));
    await tester.settle();
    expect(find.text('Glory be to Allah'), findsOneWidget);
    final stored = (await a.services.tasbeeh.load())!;
    expect(stored.last, 'subhanAllah');
    expect(stored.of(tasbeehList[0]), 1);
    expect(stored.of(tasbeehList[1]), 1);
    await tester.leave();
  });

  testWidgets('a goal of any size can be typed', (tester) async {
    final a = app();
    await tester.start(a);
    unawaited(
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .push('/tasbeeh/hawqala'),
    );
    await tester.settle();
    final goal = find.textContaining('My goal');
    await tester.ensureVisible(goal);
    await tester.settle();
    await tester.tap(goal);
    await tester.settle();
    await tester.enterText(find.byType(TextField), '70');
    await tester.settle();
    await tester.tap(find.text('Save'));
    await tester.settle();
    expect(find.text('/ 70'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('vibration can be turned down to milestones only', (
    tester,
  ) async {
    final a = app(
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        athkar: AthkarSettings(
          haptics: HapticSettings(intensity: 30, milestonesOnly: true),
        ),
      ),
    );
    await tester.start(a);
    unawaited(
      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .push('/tasbeeh/beforeSleep'),
    );
    await tester.settle();
    final ring = find.byKey(const ValueKey('tasbeeh-tap'));
    for (var i = 0; i < 100; i++) {
      await tester.tap(ring);
      await tester.pump();
    }
    expect(a.device.pulses, [
      for (var i = 0; i < 2; i++) (HapticCue.milestone, 30),
      (HapticCue.complete, 30),
    ]);
    await tester.leave();
  });

  testWidgets('the counter fits small and wide screens', (tester) async {
    for (final size in const [
      Size(320, 560),
      Size(800, 360),
      Size(1024, 1366),
    ]) {
      await tester.start(app(), size: size);
      final router = GoRouter.of(tester.element(find.byType(Navigator).first));
      for (final item in tasbeehList) {
        router.go('/tasbeeh/${item.id}');
        await tester.settle();
        expect(tester.takeException(), isNull, reason: '$size ${item.id}');
        final ring = tester.getSize(find.byKey(const ValueKey('tasbeeh-tap')));
        expect(ring.width, greaterThanOrEqualTo(48));
        expect(ring.height, greaterThanOrEqualTo(48));
      }
      await tester.leave();
    }
  });

  testWidgets('answering the fasting question plans the reminders', (
    tester,
  ) async {
    final a = app(hour: 9);
    await tester.start(a);
    final before = a.scheduler.plans.length;
    await tester.tap(find.text('No'));
    await tester.settle();
    expect(a.scheduler.plans.length, greaterThan(before));
    expect(
      a.scheduler.plans.last.reminders.map((r) => r.id),
      isNot(contains('2026-03-10|fasting|iftar15')),
    );
    await tester.leave();
  });

  testWidgets('the countdown preview shows iftar while fasting', (
    tester,
  ) async {
    final a = app(hour: 9);
    await tester.start(a);
    await tester.tap(find.text('Yes'));
    await tester.settle();
    expect(a.scheduler.plans.last.fasts, isNotEmpty);
    await tester.go('/section/countdown');
    expect(find.textContaining('Iftar · '), findsOneWidget);
    await tester.ensureVisible(find.text('Iftar countdown'));
    await tester.settle();
    await tester.tap(find.text('Iftar countdown'));
    await tester.settle();
    expect(find.textContaining('Iftar · '), findsNothing);
    await tester.leave();
  });

  testWidgets('a page shows what it loads while it still opens', (
    tester,
  ) async {
    await tester.open(app(), '/settings');
    await tester.tap(find.text('Appearance'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final pages = tester.widgetList<SnapshotWidget>(
      find.byType(SnapshotWidget, skipOffstage: false),
    );
    expect(pages, isNotEmpty);
    expect(pages.where((page) => page.controller.allowSnapshotting), isEmpty);
    await tester.leave();
  });

  testWidgets('Appearance opens with the choice of app icons', (tester) async {
    final a = app();
    a.device.iconDelay = const Duration(milliseconds: 100);
    await tester.open(a, '/settings');
    await tester.settle();
    await tester.tap(find.text('Appearance'));
    // The first frame of the page, before anything could still load.
    while (find.text('Accent color').evaluate().isEmpty) {
      await tester.pump(const Duration(milliseconds: 1));
    }
    expect(find.text('App icon'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('the countdown preview shows iftar without a fast today', (
    tester,
  ) async {
    // Before Maghrib, and after it, when the next one is tomorrow's.
    for (final hour in [9, 19]) {
      final a = app(hour: hour);
      await tester.open(a, '/section/countdown');
      expect(a.scheduler.plans.last.fasts, isEmpty);
      expect(find.textContaining('Iftar · '), findsOneWidget);
      expect(find.textContaining('-'), findsNothing);
      await tester.leave();
    }
  });

  testWidgets('widget and notification previews follow their options', (
    tester,
  ) async {
    final a = app();
    await tester.start(a);
    final router = GoRouter.of(tester.element(find.byType(NavigationBar)))
      ..go('/section/widget');
    await tester.settle();
    expect(find.text('Algiers'), findsOneWidget);
    // The other widget: the whole day, with the date and city on one line.
    await tester.tap(find.text('Today’s prayers'));
    await tester.settle();
    expect(find.textContaining('AH · Algiers'), findsOneWidget);
    expect(find.text('Isha'), findsOneWidget);
    expect(find.text('All prayer times'), findsNothing);
    await tester.tap(find.text('Next prayer'));
    await tester.settle();
    expect(find.text('Isha'), findsNothing);
    await tester.ensureVisible(find.text('City'));
    await tester.settle();
    await tester.tap(find.text('City'));
    await tester.settle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 900));
    await tester.settle();
    expect(find.text('Asr'), findsOneWidget);
    expect(find.text('Algiers'), findsNothing);
    expect(a.store.value.widget.showPlace, isFalse);

    // Off in the countdown, then on in reminders.
    for (final (page, before, after) in [
      ('countdown', findsOneWidget, findsNothing),
      ('reminderLook', findsNothing, findsOneWidget),
    ]) {
      router.go('/section/$page');
      await tester.settle();
      expect(find.textContaining('Algiers'), before);
      await tester.ensureVisible(find.text('City'));
      await tester.settle();
      await tester.tap(find.text('City'));
      await tester.settle();
      expect(find.textContaining('Algiers'), after);
    }
    expect(a.store.value.notifications.persistent.showPlace, isFalse);
    expect(a.store.value.notifications.look.showPlace, isTrue);

    await tester.ensureVisible(find.text('Pop up on screen'));
    await tester.settle();
    await tester.tap(find.text('Pop up on screen'));
    await tester.settle();
    expect(a.store.value.notifications.look.popUp, isFalse);

    await tester.ensureVisible(find.text('Try a notification'));
    await tester.settle();
    await tester.tap(find.text('Try a notification'));
    await tester.settle();
    expect(a.scheduler.shown, hasLength(1));
    await tester.leave();
  });

  testWidgets('animations are skipped when motion is reduced', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.start(app());
    await tester.openWholeDay();
    await tester.ensureVisible(find.byTooltip('Next day'));
    await tester.settle();
    await tester.tap(find.byTooltip('Next day'));
    await tester.pump();
    await tester.pump();
    // During a slide both days would be on screen.
    expect(
      find.descendant(of: find.byType(DayScreen), matching: find.text('Fajr')),
      findsOneWidget,
    );
    await tester.leave();
  });

  group('alarms', () {
    testWidgets('creates an alarm with a live preview', (tester) async {
      final a = app();
      await tester.start(a);
      await tester.openTab('Alarms');
      await tester.tap(find.byType(FloatingActionButton));
      await tester.settle();
      // The default is 30 minutes before a 05:00 Fajr.
      expect(find.text('04:30'), findsOneWidget);
      expect(find.text('Wed, Mar 11'), findsOneWidget);
      await tester.ensureVisible(find.text('Save'));
      await tester.tap(find.text('Save'));
      await tester.settle();
      final saved = (await a.services.alarms.all()).single;
      expect(saved.offset, const Minutes(30));
      expect(find.textContaining('30 minutes before Fajr'), findsWidgets);
      await tester.pump(const Duration(milliseconds: 500));
      expect(a.scheduler.plans.last.alarms, isNotEmpty);
      await tester.leave();
    });

    testWidgets('the switch turns it off, a swipe deletes, undo restores', (
      tester,
    ) async {
      final a = app();
      await a.services.alarms.save(const Alarm(id: AlarmId('one')));
      await tester.start(a);
      await tester.openTab('Alarms');
      await tester.tap(find.byType(Switch).first);
      await tester.settle();
      expect((await a.services.alarms.all()).single.enabled, isFalse);

      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.settle();
      expect(await a.services.alarms.all(), isEmpty);
      await tester.tap(find.text('Undo'));
      await tester.settle();
      expect(await a.services.alarms.all(), hasLength(1));
      await tester.leave();
    });

    testWidgets('the editor deletes too, and undo keeps the place', (
      tester,
    ) async {
      final a = app();
      for (final id in ['1', '2']) {
        await a.services.alarms.save(
          Alarm(id: AlarmId(id), label: 'Alarm $id'),
        );
      }
      await tester.start(a);
      await tester.openTab('Alarms');
      double top(String label) => tester.getTopLeft(find.text(label)).dy;
      await tester.tap(find.text('Alarm 1'));
      await tester.settle();
      await tester.tap(find.byTooltip('Delete alarm'));
      await tester.settle();
      expect(find.text('Alarm 1'), findsNothing);
      await tester.tap(find.text('Undo'));
      await tester.settle();
      expect(top('Alarm 1'), lessThan(top('Alarm 2')));
      await tester.leave();
    });

    testWidgets('the list is sorted, and the choice is saved', (tester) async {
      final a = app();
      for (final (id, label) in [('1', 'Zohr'), ('2', 'Asr')]) {
        await a.services.alarms.save(Alarm(id: AlarmId(id), label: label));
      }
      await tester.start(a);
      await tester.openTab('Alarms');
      double top(String label) => tester.getTopLeft(find.text(label)).dy;
      expect(top('Zohr'), lessThan(top('Asr')));
      await tester.tap(find.byTooltip('Sort alarms'));
      await tester.settle();
      await tester.tap(find.text('Name'));
      await tester.settle();
      expect(top('Asr'), lessThan(top('Zohr')));
      await tester.tap(find.text('Z to A'));
      await tester.settle();
      expect(top('Zohr'), lessThan(top('Asr')));
      expect(a.store.value.alarmOrder.by, AlarmSort.name);
      expect(a.store.value.alarmOrder.descending, isTrue);
      await tester.leave();
    });
  });

  group('settings', () {
    testWidgets('search finds an option inside a section', (tester) async {
      await tester.start(app());
      await tester.openTab('Settings');
      await tester.enterText(find.byType(TextField), 'pure black');
      await tester.settle();
      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('Prayer time method'), findsNothing);
      await tester.leave();
    });

    testWidgets('search finds what can be hidden, resized and reset', (
      tester,
    ) async {
      await tester.start(app());
      await tester.openTab('Settings');
      for (final (query, pages) in [
        ('below the arabic', ['Appearance', 'Athkar', 'Quran']),
        ('reward', ['Appearance', 'Athkar']),
        ('size below', ['Appearance', 'Athkar', 'Quran']),
        ('midnight', ['Language and display']),
        ('reset this page', ['Appearance', 'Athkar', 'Quran']),
      ]) {
        await tester.enterText(find.byType(TextField), query);
        await tester.settle();
        expect(
          [
            for (final tile in tester.widgetList<ListTile>(
              find.byType(ListTile),
            ))
              (tile.title! as Text).data,
          ],
          unorderedEquals(pages),
          reason: query,
        );
      }
      await tester.leave();
    });

    testWidgets('a change is saved and re-plans', (tester) async {
      final a = app();
      await tester.start(a);
      await tester.openTab('Settings');
      await tester.tap(find.text('Notifications'));
      await tester.settle();
      expect(find.byType(NotificationSettingsView), findsOneWidget);
      final before = a.scheduler.plans.length;
      await tester.tap(find.text('Reminders'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(a.store.value.notifications.enabled, isFalse);
      expect(a.scheduler.plans.length, greaterThan(before));
      expect(a.scheduler.plans.last.reminders, isEmpty);
      await tester.leave();
    });
  });

  testWidgets('onboarding leads to home without a network or GPS', (
    tester,
  ) async {
    final a = app(settings: const AppSettings());
    await tester.start(a);
    expect(find.text('Welcome to Ascend'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.settle();
    await tester.enterText(find.byType(TextField).first, 'algi');
    await tester.settle();
    await tester.tap(find.text('Algiers').first);
    await tester.settle();
    await tester.tap(find.text('Continue'));
    await tester.settle();
    // The method was suggested from the country.
    expect(find.textContaining('Algerian Ministry'), findsWidgets);
    await tester.tap(find.text('Continue'));
    await tester.settle();
    // Nothing rings that was not asked for.
    expect(find.text('Wake up for Fajr?'), findsOneWidget);
    expect(await a.services.alarms.all(), isEmpty);
    await tester.tap(find.byType(Switch));
    await tester.settle();
    final alarm = (await a.services.alarms.all()).single;
    expect(alarm.enabled, isTrue);
    expect(alarm.anchor, const PrayerAnchor(Prayer.fajr));
    expect(alarm.offset, const Minutes(30));
    // Going back finds it again, and it can be switched off.
    await tester.tap(find.text('Back'));
    await tester.settle();
    await tester.tap(find.text('Continue'));
    await tester.settle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    await tester.tap(find.byType(Switch));
    await tester.settle();
    expect(await a.services.alarms.all(), isEmpty);
    await tester.tap(find.text('Continue'));
    await tester.settle();
    await tester.tap(find.text('Start'));
    await tester.settle();
    expect(a.store.value.onboarded, isTrue);
    expect(find.byType(NavigationBar), findsOneWidget);
    await tester.leave();
  });

  group('every screen lays out', () {
    // Overflow and missing-localization errors fail these.
    final variants = <String, (AppSettings, double, Size)>{
      'Arabic, right to left': (
        const AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(
            language: AppLanguage.arabic,
            arabicDigits: true,
          ),
        ),
        1,
        const Size(360, 740),
      ),
      'French, small phone, text at 200%': (
        const AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(
            language: AppLanguage.french,
            clock: ClockFormat.twelveHours,
          ),
        ),
        2,
        const Size(360, 640),
      ),
    };
    for (final MapEntry(key: name, value: (settings, scale, size))
        in variants.entries) {
      testWidgets(name, (tester) async {
        await tester.start(
          app(
            settings: settings.copyWith(
              fasting: const FastingSettings(
                askOnHome: true,
                plan: FastingPlan(days: {}),
              ),
            ),
          ),
          size: size,
          textScale: scale,
        );
        final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        for (var i = 0; i < bar.destinations.length; i++) {
          bar.onDestinationSelected!(i);
          await tester.settle();
          expect(tester.takeException(), isNull, reason: 'tab $i');
        }
        bar.onDestinationSelected!(2);
        await tester.settle();
        Finder answer(int index) => find.descendant(
          of: find.byType(FastingQuestion),
          matching: find.byType(FilledButton).at(index),
        );
        final note = find.descendant(
          of: find.byType(FastingNote),
          matching: find.byType(TextButton),
        );
        Future<void> tapIn(Finder target, String step) async {
          await tester.ensureVisible(target);
          await tester.settle();
          await tester.tap(target);
          await tester.settle();
          expect(tester.takeException(), isNull, reason: step);
        }

        await tapIn(answer(1), 'fasting countdown');
        final card = find.descendant(
          of: find.byType(IftarRow),
          matching: find.byType(InkWell),
        );
        await tapIn(card, 'changing the answer');
        await tapIn(answer(0), 'not fasting');
        expect(note, findsOneWidget);
        final day = find.descendant(
          of: find.byType(UpcomingTimes),
          matching: find.byIcon(Icons.chevron_right_outlined),
        );
        await tapIn(day, 'day');
        expect(find.byType(DayScreen), findsOneWidget);
        await tester.goBack();
        final date = find.descendant(
          of: find.byType(HijriDateCard),
          matching: find.byIcon(Icons.chevron_right_outlined),
        );
        await tapIn(date, 'calendar');
        expect(find.byType(CalendarScreen), findsOneWidget);

        final router = GoRouter.of(tester.element(find.byType(CalendarScreen)));
        for (final path in [
          '/fasting',
          '/moon',
          '/month',
          '/forbidden-times',
          '/qibla',
          '/location',
          '/reliability',
          '/read-athkar/morning',
          '/tasbeeh',
          for (final item in tasbeehList) '/tasbeeh/${item.id}',
          for (final section in SettingsSection.values)
            if (section != SettingsSection.about) '/section/${section.name}',
          '/reminder/jumuah',
        ]) {
          router.go(path);
          await tester.settle();
          expect(tester.takeException(), isNull, reason: path);
        }
        router.go('/alarms');
        await tester.settle();
        await tester.tap(find.byType(FloatingActionButton));
        await tester.settle();
        expect(tester.takeException(), isNull, reason: 'alarm editor');
        // Every kind of time and repeat, then a time for each day.
        await tapIn(
          find.descendant(
            of: find.byType(AlarmTimeEditor),
            matching: find.byWidgetPredicate((w) => w is SegmentedButton),
          ),
          'clock time',
        );
        Finder rows(Type editor) => find.descendant(
          of: find.byType(editor),
          matching: find.byIcon(Icons.unfold_more_outlined),
        );
        for (final (index, name) in ['name', 'snooze'].indexed) {
          await tapIn(rows(AlarmDetailsEditor).at(index + 1), name);
          await tapIn(find.byType(FilledButton).last, 'back from $name');
        }
        await tapIn(rows(AlarmRepeatRow), 'repeat');
        // Every kind of repeat, then a time for each day.
        final kinds = find.descendant(
          of: find.byType(AlarmRepeatEditor),
          matching: find.byWidgetPredicate((w) => w is RadioListTile),
        );
        for (final index in [7, 6, 5, 4, 3, 2]) {
          await tapIn(kinds.at(index), 'repeat $index');
        }
        final days = find.descendant(
          of: find.byType(AlarmRepeatEditor),
          matching: find.byType(ChoiceGrid),
        );
        for (final index in [0, 2]) {
          await tapIn(
            find.descendant(of: days, matching: find.byType(InkWell)).at(index),
            'day $index',
          );
        }
        await tapIn(
          find.descendant(
            of: find.byType(AlarmRepeatEditor),
            matching: find.byIcon(Icons.add_outlined),
          ),
          'every two weeks',
        );
        await tapIn(
          find.descendant(
            of: find.byType(AlarmRepeatEditor),
            matching: find.byType(Switch),
          ),
          'a time for each day',
        );
        await tester.leave();
      });
    }
  });

  testWidgets('tasbeeh counts, moves on, and can be undone', (tester) async {
    await tester.start(app());
    await tester.openTab('Athkar');
    await tester.tap(find.textContaining('Dhikr counter'));
    await tester.settle();
    await tester.scrollUntilVisible(find.text('Before sleep'), 200);
    await tester.tapOn(find.text('Before sleep'));
    final ring = find.byKey(const ValueKey('tasbeeh-tap'));
    for (var i = 0; i < 33; i++) {
      await tester.tap(ring);
      await tester.pump();
    }
    await tester.settle();
    expect(find.text('Praise be to Allah'), findsOneWidget);
    expect(find.textContaining('Today: 33'), findsOneWidget);
    await tester.tap(find.byTooltip('Undo one'));
    await tester.settle();
    expect(find.text('Glory be to Allah'), findsOneWidget);
    expect(find.textContaining('Today: 32'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('the sunrise and Duha bells turn reminders on', (tester) async {
    final a = TestApp(
      now: local(_zone, 2026, 3, 10, 13),
      calculator: const AdhanDartCalculator(),
    );
    await tester.start(a);
    await tester.openWholeDay();
    for (final name in ['Sunrise', 'Duha']) {
      final bell = find.byTooltip('$name · Off · Every day');
      await tester.ensureVisible(bell);
      await tester.settle();
      await tester.tap(bell);
      await tester.settle();
      expect(find.text('$name · Sound · Every day'), findsOneWidget);
    }
    expect(a.store.value.notifications.hasReminder(ExtraTime.sunrise), isTrue);
    expect(a.store.value.notifications.hasReminder(ExtraTime.duha), isTrue);

    // Out of sight, the other times keep their reminders.
    await tester.tapOn(find.text('Only the prayers'));
    expect(find.byTooltip('Sunrise · Sound · Every day'), findsNothing);
    expect(find.text('Duha'), findsNothing);
    expect(find.text('Midnight'), findsNothing);
    expect(find.text('Their reminders still arrive'), findsOne);
    expect(a.store.value.notifications.hasReminder(ExtraTime.duha), isTrue);
    // It stays that way, and the settings have it too.
    await tester.go('/section/display');
    await tester.go('/day');
    expect(find.text('Isha'), findsOne);
    expect(find.text('Midnight'), findsNothing);
    await tester.go('/section/display');
    await tester.tapOn(find.widgetWithText(SwitchListTile, 'Other times'));
    await tester.go('/day');
    expect(find.text('Midnight'), findsOne);
    expect(find.byTooltip('Sunrise · Sound · Every day'), findsOne);
    await tester.leave(6);
  });

  testWidgets('an alarm every two weeks, at a clock time', (tester) async {
    final a = app();
    await tester.start(a, size: const Size(412, 1600));
    await tester.openTab('Alarms');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    Future<void> tapText(String text) async {
      // The page behind the editor may show the same word.
      final target = find.text(text).last;
      await tester.ensureVisible(target);
      await tester.settle();
      await tester.tap(target);
      await tester.settle();
    }

    await tapText('Clock time');
    expect(find.text('Wed, Mar 11'), findsOneWidget);
    await tapText('Repeat');
    await tapText('Weekly');
    await tester.tap(find.byTooltip('Increase How often'));
    await tester.settle();
    expect(find.text('Every 2 weeks'), findsOneWidget);
    // It begins with the day of today. With no day chosen it could never ring,
    // so it cannot be saved.
    await tapText('Tue');
    await tapText('Done');
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
          .onPressed,
      isNull,
    );
    await tapText('Repeat');
    await tapText('Fri');
    await tapText('Done');
    await tapText('Save');
    final saved = (await a.services.alarms.all()).single;
    expect(saved.anchor, const ClockAnchor(MinuteOfDay(360)));
    expect((saved.repeat as WeeklyRepeat).every, 2);
    expect(find.text('Every 2 weeks: Fri'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('touch targets and labels meet the guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.start(app());
    for (final tab in ['Prayers', 'Alarms', 'Settings']) {
      await tester.openTab(tab);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    await tester.openTab('Prayers');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
    await tester.leave();
  });
}
