import 'dart:convert';

import 'package:ascend/core/floating_bar.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// Saving, sharing, suggestions, shortcuts and the layout of wide windows.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late TestApp app;
  late List<String> shared;

  setUpAll(initializeDateFormatting);

  Future<GoRouter> start(
    WidgetTester tester, {
    Size size = const Size(412, 915),
  }) async {
    shared = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Share.invoke') shared.add(call.arguments as String);
        return null;
      },
    );
    app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));
    await tester.start(app, size: size);
    return GoRouter.of(tester.element(find.byType(Scaffold).first));
  }

  testWidgets('a day can be shared', (tester) async {
    await start(tester);
    await tester.tapOn(find.text('Share'));
    expect(shared.last, startsWith('Prayer times · Algiers\n'));
    expect(shared.last, contains('Asr: 15:45'));
    await tester.leave(6);
  });

  testWidgets('the times of a period can be saved to print or for a calendar', (
    tester,
  ) async {
    final router = await start(tester);
    router.go('/month');
    await tester.load();
    // It opens at today, below the buttons.
    await tester.tap(find.byTooltip('Back to top'));
    await tester.load();
    Future<String> save(String period, String kind, String file) async {
      await tester.tap(find.byTooltip('Download prayer times'));
      await tester.load();
      await tester.tapOn(find.text(period).last);
      await tester.tapOn(find.text(kind));
      await tester.tapOn(find.text('Save'));
      while (!app.files.saved.containsKey(file)) {
        await tester.load();
      }
      await tester.load();
      expect(find.text('Saved'), findsOne);
      return latin1.decode(app.files.saved[file]!);
    }

    final month = await save(
      'Ramadan 1447',
      'PDF to print',
      'ascend-2026-02-18_2026-03-19.pdf',
    );
    expect(month, startsWith('%PDF'));
    expect(month, contains('/Count 1 '));
    final year = await save(
      '2026',
      'PDF to print',
      'ascend-2026-01-01_2026-12-31.pdf',
    );
    expect(year, contains('/Count 12 '));
    // It is Ramadan already, which is the month on show.
    final ramadan = await save(
      'Ramadan 1447',
      'Calendar app',
      'ascend-2026-02-18_2026-03-19.ics',
    );
    expect('BEGIN:VEVENT'.allMatches(ramadan), hasLength(30 * 5));
  });

  testWidgets('a suggested alarm can be checked, then saved', (tester) async {
    final router = await start(tester);
    router.go('/alarms');
    await tester.load();
    await tester.tapOn(find.text('30 minutes before Fajr'));
    expect(await app.services.alarms.all(), isEmpty);
    await tester.tapOn(find.text('Save'));
    final alarm = (await app.services.alarms.all()).single;
    expect(alarm.offset.value, 30);
    expect(alarm.direction, AlarmDirection.before);
    expect((alarm.repeat as WeeklyRepeat).weekdays, WeeklyRepeat.allDays);
    expect(find.text('Suggestions'), findsNothing);
    await tester.leave(6);
  });

  testWidgets('Back from a launcher shortcut finds the prayers', (
    tester,
  ) async {
    await start(tester);
    for (final (page, title) in [
      ('qibla', 'Qibla'),
      ('widget/day', 'Widgets'),
    ]) {
      await tester.binding.handlePushRoute('ascend://open/$page');
      await tester.load();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsWidgets,
      );
      await tester.binding.handlePopRoute();
      await tester.load();
      expect(find.byType(FloatingBar).hitTestable(), findsOneWidget);
      expect(find.text('Asr'), findsWidgets);
    }
    // A link that leads nowhere shows the prayers and no error page.
    await tester.binding.handlePushRoute('ascend://open/nowhere');
    await tester.load();
    expect(find.byType(FloatingBar).hitTestable(), findsOneWidget);
    await tester.leave(6);
  });

  testWidgets('wide windows have the pages beside the content', (tester) async {
    final router = await start(tester, size: const Size(1000, 700));
    expect(find.byType(FloatingBar), findsNothing);
    final rail = find.byType(NavigationRail);
    for (final (label, path) in [
      ('Alarms', '/alarms'),
      ('Settings', '/settings'),
    ]) {
      await tester.tap(find.descendant(of: rail, matching: find.text(label)));
      await tester.load();
      expect(router.state.uri.path, path);
    }
    // Rows do not stretch over the whole window.
    expect(
      tester.getSize(find.byType(SearchBar).hitTestable()).width,
      lessThan(720),
    );
    // Turning the phone keeps the page.
    tester.view.physicalSize = const Size(400, 800);
    await tester.load();
    expect(rail, findsNothing);
    expect(router.state.uri.path, '/settings');
    await tester.leave(6);
  });

  testWidgets('nothing overflows on its side', (tester) async {
    final router = await start(tester, size: const Size(740, 360));
    for (final path in [
      ...['/', '/alarms', '/settings', '/calendar', '/month', '/moon'],
      ...['/qibla', '/section/notifications'],
    ]) {
      router.go(path);
      await tester.load();
      expect(tester.takeException(), isNull, reason: path);
    }
    await tester.leave(6);
  });
}
