import 'package:ascend/app.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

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
}
