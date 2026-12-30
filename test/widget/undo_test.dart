import 'dart:typed_data';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

void main() {
  final now = local('Africa/Algiers', 2026, 5, 7, 13);
  const off = AppSettings(
    onboarded: true,
    place: algiers,
    notifications: NotificationSettings(enabled: false),
  );

  testWidgets('a tap on a bell can be taken back', (tester) async {
    final app = TestApp(now: now);
    await tester.start(app);
    await tester.openWholeDay();
    for (final name in ['Asr · Sound · Today', 'Sunrise · Off · Every day']) {
      final before = app.store.value.notifications.toJson();
      await tester.tapOn(find.byTooltip(name));
      expect(app.store.value.notifications.toJson(), isNot(before));
      await tester.tapOn(find.text('Undo'));
      expect(app.store.value.notifications.toJson(), before);
      expect(find.byTooltip(name), findsOneWidget);
    }
    await tester.leave(3);
  });

  testWidgets(
    'no bell rings while reminders are off, and one tap offers them',
    (tester) async {
      final app = TestApp(now: now, settings: off);
      await tester.start(app);
      await tester.openWholeDay();
      expect(find.byTooltip('Asr · Sound · Today'), findsNothing);
      await tester.tapOn(find.byTooltip('Asr · Reminders are off'));
      expect(app.store.value.notifications.enabled, isFalse);
      await tester.tapOn(find.text('Turn on'));
      expect(app.store.value.notifications.enabled, isTrue);
      expect(find.byTooltip('Asr · Sound · Today'), findsOneWidget);
      await tester.leave(3);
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
      await tester.leave(3);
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
    await tester.load();
    expect(find.byType(SnackBar), findsNothing);

    await tester.tapOn(find.byType(FloatingActionButton));
    await tester.tapOn(find.text('Name'));
    await tester.enterText(find.byType(TextField), 'Suhoor');
    await tester.tapOn(find.text('Done'));
    await tester.binding.handlePopRoute();
    await tester.load();
    expect(find.text('Suhoor'), findsNothing);
    // The message and its button share a line.
    expect(
      tester.getCenter(find.text('Changes not saved')).dy,
      moreOrLessEquals(tester.getCenter(find.text('Keep editing')).dy),
    );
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
    await tester.leave(3);
  });

  testWidgets('a saved alarm that cannot ring says so', (tester) async {
    final app = TestApp(now: now)..device.blocked = true;
    await openEditor(tester, app);
    await tester.tapOn(find.text('Save'));
    // In the message, and on the page as long as it lasts.
    expect(find.textContaining('Notifications are off'), findsNWidgets(2));
    await tester.leave(3);
  });

  testWidgets('a cleared count comes back until counting goes on', (
    tester,
  ) async {
    await tester.open(TestApp(now: now), '/tasbeeh/subhanAllah');
    final count = find.byKey(const ValueKey('tasbeeh-tap'));
    // Scrolling to a button would turn the page.
    Future<void> press(Finder target) async {
      await tester.tap(target);
      await tester.load();
    }

    for (var i = 0; i < 3; i++) {
      await tester.tap(count);
      await tester.load(1);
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
    await tester.leave(3);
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
      await tester.load(2);
    }
    await tester.tapOn(clear);
    expect(changes(), isEmpty);
    await tester.tapOn(find.text('Undo'));
    expect(changes(), days);
    await tester.leave(3);
  });

  testWidgets('another day shows the way back', (tester) async {
    await tester.start(TestApp(now: now));
    await tester.openWholeDay();
    final back = find.byIcon(Icons.today_outlined);
    expect(back, findsNothing);
    await tester.tapOn(find.byTooltip('Next day'));
    await tester.tapOn(find.byTooltip('Next day'));
    expect(back, findsOneWidget);
    await tester.tapOn(back);
    expect(back, findsNothing);
    expect(find.byTooltip('Asr · Sound · Today'), findsOneWidget);
    await tester.leave(3);
  });

  testWidgets('accents are read out by name', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.open(TestApp(now: now), '/section/appearance');
    for (final name in ['Green', 'Blue', 'Olive', 'Monochrome']) {
      expect(find.bySemanticsLabel(name), findsOneWidget);
    }
    semantics.dispose();
    await tester.leave(3);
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
      await tester.leave(3);
    }
  });
}
