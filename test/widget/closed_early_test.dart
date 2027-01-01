import 'dart:async';

import 'package:ascend/core/sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// What is still going on when the user closes a sheet or leaves a page.
void main() {
  setUpAll(initializeDateFormatting);

  TestApp newApp() => TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));

  testWidgets('a sheet closes once, and the page below stays', (tester) async {
    late ModalRoute<Object?> sheet;
    await tester.pumpWidget(const MaterialApp(home: Text('Home')));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator))
      ..push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Page')),
        ),
      );
    await tester.settle();
    Future<void> open() async {
      unawaited(
        showSheet<void>(tester.element(find.text('Page')), (context) {
          sheet = ModalRoute.of(context)!;
          return const Text('Sheet');
        }),
      );
      await tester.settle();
    }

    await open();
    sheet.closeIfOpen();
    await tester.settle();
    expect(find.text('Sheet'), findsNothing);
    expect(find.text('Page'), findsOne);

    // The user closes it first. It is still sliding away, then it is gone.
    await open();
    navigator.pop();
    await tester.pump(const Duration(milliseconds: 20));
    expect(find.text('Sheet'), findsOne);
    sheet.closeIfOpen();
    await tester.settle();
    sheet.closeIfOpen();
    await tester.settle();
    expect(find.text('Page'), findsOne);
  });

  testWidgets('an alarm that failed to save can be saved again', (
    tester,
  ) async {
    final app = newApp();
    await tester.open(app, '/alarms', size: const Size(412, 1000));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.settle();
    app.device.whileAsked = () async => throw StateError('no answer');
    final save = find.widgetWithText(FilledButton, 'Save');
    final errors = <Object>[];
    runZonedGuarded(
      tester.widget<FilledButton>(save).onPressed!,
      (error, _) => errors.add(error),
    );
    await tester.settle();
    expect(errors.single, isStateError);
    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);

    app.device.whileAsked = null;
    await tester.tap(save);
    await tester.settle();
    expect(save, findsNothing);
    expect(await app.services.alarms.all(), hasLength(1));
    await tester.leave(10);
  });

  for (final (page, button) in [
    ('/section/reminderLook', 'Try a notification'),
    ('/section/alarms', 'Start test'),
    ('/reliability', 'Allow'),
  ]) {
    testWidgets('leaving $page during the question is no error', (
      tester,
    ) async {
      final app = newApp();
      app.device.blocked = page == '/reliability';
      final answer = Completer<void>();
      app.device.whileAsked = () => answer.future;
      await tester.open(app, page, size: const Size(412, 5000));
      await tester.tapOn(find.text(button).first);
      await tester.go('/alarms');
      answer.complete();
      await tester.load();
      expect(tester.takeException(), isNull);
      await tester.leave(10);
    });
  }
}
