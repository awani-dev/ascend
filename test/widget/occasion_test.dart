import 'package:ascend/app.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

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

  /// Removes the app and lets its timers finish.
  Future<void> stop() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 1));
  }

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
  WidgetController.hitTestWarningShouldBeFatal = true;
  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.settle();
    await tester.tap(target);
    await tester.settle();
  }

  testWidgets('an alarm for fasting days waits until there is one', (
    tester,
  ) async {
    final a = TestApp(
      now: local('Africa/Algiers', 2026, 5, 7, 13),
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        fasting: FastingSettings(plan: FastingPlan(days: {})),
      ),
    );
    await tester.start(a, size: const Size(412, 1800));
    await tester.openTab('Alarms');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    await tapText(tester, 'Fasting days');
    expect(find.text('Waits for your next day of fasting'), findsOneWidget);

    // The plan is one tap away, and the editor is still there afterwards.
    await tapText(tester, 'Fasting plan');
    await tapText(tester, 'Mondays and Thursdays');
    await tester.binding.handlePopRoute();
    await tester.settle();
    expect(find.textContaining('Mon, May 11'), findsOneWidget);
    await tapText(tester, 'Save');
    expect(
      (await a.services.alarms.all()).single.occasion,
      AlarmOccasion.fasting,
    );
    expect(find.text('Fasting days'), findsOneWidget);
    expect(a.scheduler.plans.last.alarms, isNotEmpty);
    await tester.stop();
  });

  testWidgets('an alarm for Ramadan says so in the list', (tester) async {
    final a = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));
    await tester.start(a, size: const Size(412, 1800));
    await tester.openTab('Alarms');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    await tapText(tester, 'Ramadan');
    await tapText(tester, 'Save');
    expect(find.text('Ramadan'), findsOneWidget);
    await tester.stop();
  });
}
