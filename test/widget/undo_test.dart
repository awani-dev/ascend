import 'dart:typed_data';

import 'package:ascend/app.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/home.dart';

extension on WidgetTester {
  /// Files and the database need real time.
  Future<void> settle([int steps = 8]) async {
    for (var i = 0; i < steps; i++) {
      await runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> open(TestApp app, [String? page]) async {
    view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(app.wrap(const AscendApp()));
    await settle();
    if (page != null) {
      GoRouter.of(element(find.byType(NavigationBar))).go(page);
      await settle();
    }
  }

  Future<void> tapOn(Finder target) async {
    await ensureVisible(target);
    await settle(3);
    await tap(target);
    await settle();
  }

  Future<void> stop() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 3));
  }
}

void main() {
  final now = local('Africa/Algiers', 2026, 5, 7, 13);
  const off = AppSettings(
    onboarded: true,
    place: algiers,
    notifications: NotificationSettings(enabled: false),
  );

  testWidgets('a tap on a bell can be taken back', (tester) async {
    final app = TestApp(now: now);
    await tester.open(app);
    await openWholeDay(tester);
    for (final name in ['Asr · Sound · Today', 'Sunrise · Off · Every day']) {
      final before = app.store.value.notifications.toJson();
      await tester.tapOn(find.byTooltip(name));
      expect(app.store.value.notifications.toJson(), isNot(before));
      await tester.tapOn(find.text('Undo'));
      expect(app.store.value.notifications.toJson(), before);
      expect(find.byTooltip(name), findsOneWidget);
    }
    await tester.stop();
  });

  testWidgets(
    'no bell rings while reminders are off, and one tap offers them',
    (tester) async {
      final app = TestApp(now: now, settings: off);
      await tester.open(app);
      expect(find.byTooltip('Asr · Sound · Today'), findsNothing);
      await tester.tapOn(find.byTooltip('Asr · Reminders are off'));
      expect(app.store.value.notifications.enabled, isFalse);
      await tester.tapOn(find.text('Turn on'));
      expect(app.store.value.notifications.enabled, isTrue);
      expect(find.byTooltip('Asr · Sound · Today'), findsOneWidget);
      await tester.stop();
    },
  );

  for (final page in ['athkar', 'fasting']) {
    testWidgets('the $page settings say that reminders are off', (
      tester,
    ) async {
      final app = TestApp(now: now, settings: off);
      await tester.open(app, '/section/$page');
      await tester.tapOn(find.text('Turn on'));
      expect(app.store.value.notifications.enabled, isTrue);
      expect(find.text('Turn on'), findsNothing);
      await tester.stop();
    });
  }

  Future<void> openEditor(WidgetTester tester, TestApp app) async {
    await tester.open(app, '/alarms');
    await tester.tapOn(find.byType(FloatingActionButton));
  }

  testWidgets('an alarm editor closed by mistake opens again as it was', (
    tester,
  ) async {
    final app = TestApp(now: now);
    await openEditor(tester, app);
    // Nothing was changed, so there is nothing to say.
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.byType(SnackBar), findsNothing);

    await tester.tapOn(find.byType(FloatingActionButton));
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Suhoor');
    await tester.settle();
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.byType(TextField), findsNothing);
    await tester.tapOn(find.text('Keep editing'));
    expect(find.text('Suhoor'), findsOneWidget);
    await tester.tapOn(find.text('Save'));
    expect((await app.services.alarms.all()).single.label, 'Suhoor');
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.textContaining('Rings in'),
      ),
      findsOneWidget,
    );
    await tester.stop();
  });

  testWidgets('a saved alarm that cannot ring says so', (tester) async {
    final app = TestApp(now: now)..device.blocked = true;
    await openEditor(tester, app);
    await tester.tapOn(find.text('Save'));
    // In the message, and on the page as long as it lasts.
    expect(find.textContaining('Notifications are off'), findsNWidgets(2));
    await tester.stop();
  });

  testWidgets('a cleared count comes back until counting goes on', (
    tester,
  ) async {
    await tester.open(TestApp(now: now), '/tasbeeh/subhanAllah');
    final count = find.byKey(const ValueKey('tasbeeh-tap'));
    // Scrolling to a button would turn the page.
    Future<void> press(Finder target) async {
      await tester.tap(target);
      await tester.settle();
    }

    for (var i = 0; i < 3; i++) {
      await tester.tap(count);
      await tester.settle(1);
    }
    expect(find.text('Today: 3'), findsOneWidget);
    await press(find.byTooltip('Start again').hitTestable());
    expect(find.text('Today: 0'), findsOneWidget);
    await press(find.byTooltip('Undo').hitTestable());
    expect(find.text('Today: 3'), findsOneWidget);

    await press(find.byTooltip('Start again').hitTestable());
    await press(count);
    expect(find.byTooltip('Undo').hitTestable(), findsNothing);
    await press(find.byTooltip('Undo one').hitTestable());
    expect(find.text('Today: 0'), findsOneWidget);
    expect(find.byTooltip('Undo').hitTestable(), findsNothing);
    await tester.stop();
  });

  testWidgets('single fasting days cleared at once come back', (tester) async {
    final days = {
      for (final day in [20, 21]) CivilDate(2026, 5, day): true,
    };
    final app = TestApp(
      now: now,
      settings: AppSettings(
        onboarded: true,
        place: algiers,
        fasting: FastingSettings(plan: FastingPlan(changes: days)),
      ),
    );
    Map<CivilDate, bool> changes() => app.store.value.fasting.plan.changes;
    await tester.open(app, '/fasting');
    final page = find.byType(Scrollable).hitTestable().first;
    final clear = find.text('Undo changes to single days');
    for (var i = 0; i < 20 && !tester.any(clear); i++) {
      await tester.drag(page, const Offset(0, -400));
      await tester.settle(2);
    }
    await tester.tapOn(clear);
    expect(changes(), isEmpty);
    await tester.tapOn(find.text('Undo'));
    expect(changes(), days);
    await tester.stop();
  });

  testWidgets('another day on home shows the way back', (tester) async {
    await tester.open(TestApp(now: now));
    await openWholeDay(tester);
    final back = find.byIcon(Icons.today_outlined);
    expect(back, findsNothing);
    await tester.tapOn(find.byTooltip('Next day'));
    await tester.tapOn(find.byTooltip('Next day'));
    expect(back, findsOneWidget);
    await tester.tapOn(back);
    expect(back, findsNothing);
    expect(find.byTooltip('Asr · Sound · Today'), findsOneWidget);
    await tester.stop();
  });

  testWidgets('accents are read out by name', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.open(TestApp(now: now), '/section/appearance');
    for (final name in ['Green', 'Blue', 'Olive', 'Monochrome']) {
      expect(find.bySemanticsLabel(name), findsOneWidget);
    }
    semantics.dispose();
    await tester.stop();
  });

  testWidgets('wallpaper colours are offered only where there are any', (
    tester,
  ) async {
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(
      () =>
          messenger.setMockMethodCallHandler(DynamicColorPlugin.channel, null),
    );
    for (final palette in [null, Int32List(65)]) {
      messenger.setMockMethodCallHandler(
        DynamicColorPlugin.channel,
        (_) async => palette,
      );
      await tester.open(TestApp(now: now), '/section/appearance');
      expect(
        find.text('Wallpaper colors'),
        palette == null ? findsNothing : findsOneWidget,
      );
      await tester.stop();
    }
  });
}
