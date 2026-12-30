import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/onboarding_permissions/presentation/delivery_warning.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/support/domain/support_ask.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

final class _OneDhikr extends EmptyAthkar {
  @override
  Future<List<Dhikr>> items(String categoryId) async => const [
    Dhikr(id: 1, arabic: 'text', repeat: 1, source: 'source'),
  ];
}

const _title = 'Glad this helped today';

void main() {
  final today = CivilDate(2026, 3, 10);

  TestApp app(SupportAsk support, {bool isAndroid = true}) => TestApp(
    now: local('Africa/Algiers', 2026, 3, 10, 9),
    athkar: _OneDhikr(),
    isAndroid: isAndroid,
    settings: AppSettings(onboarded: true, place: algiers, support: support),
  );
  final sixDays = SupportAsk(days: 6, last: today.addDays(-1));
  final due = SupportAsk(days: 7, last: today);

  test('it asks on the 7th day and every 60th after it, until answered', () {
    var ask = const SupportAsk();
    final asked = <int>[];
    for (var day = 1; day <= 130; day++) {
      final date = today.addDays(day * 2);
      ask = ask.finishedOn(date).finishedOn(date);
      if (ask.isDue(date)) asked.add(day);
      expect(ask.isDue(date.addDays(1)), isFalse);
    }
    expect(asked, [7, 67, 127]);
    const answered = SupportAsk(isAnswered: true);
    expect(answered.finishedOn(today), same(answered));
    expect(answered.isDue(today), isFalse);
  });

  testWidgets('home asks after something was finished, and never again', (
    tester,
  ) async {
    final a = app(sixDays);
    await tester.open(a, '/', size: const Size(412, 1400));
    expect(find.text(_title), findsNothing);
    await tester.go('/read-athkar/morning');
    await tester.tap(
      find.byType(CircularProgressIndicator),
      warnIfMissed: false,
    );
    await tester.load();
    // Not in the athkar themselves.
    expect(find.text(_title), findsNothing);
    await tester.go('/');
    expect(find.text(_title), findsOneWidget);
    await tester.tapOn(find.text('Maybe later'));
    expect(find.text(_title), findsNothing);
    expect(find.textContaining('We will not ask again'), findsOneWidget);
    expect(a.store.value.support.isAnswered, isTrue);
    expect(a.device.links, isEmpty);
    await tester.leave();
  });

  testWidgets('it opens Patreon, and says so if nothing can', (tester) async {
    final a = app(due)..device.hasBrowser = false;
    await tester.open(a, '/', size: const Size(412, 1400));
    await tester.tapOn(find.text('Open Patreon'));
    expect(find.textContaining('No app on this phone'), findsOneWidget);
    expect(a.store.value.support.isAnswered, isFalse);
    a.device.hasBrowser = true;
    // The message lies over the button until it leaves.
    await tester.settle(40);
    await tester.tapOn(find.text('Open Patreon'));
    expect(a.device.links, ['www.patreon.com/cw/ascendapp/membership']);
    expect(find.text(_title), findsNothing);
    await tester.leave();
  });

  testWidgets('it waits while something is wrong, and on an iPhone', (
    tester,
  ) async {
    await tester.open(app(due)..device.blocked = true, '/');
    expect(find.byType(DeliveryWarning), findsOneWidget);
    expect(find.text(_title, skipOffstage: false), findsNothing);
    await tester.leave();

    await tester.open(app(due, isAndroid: false), '/');
    expect(find.text(_title, skipOffstage: false), findsNothing);
    await tester.go('/settings');
    await tester.enterText(find.byType(TextField), 'support');
    await tester.load();
    expect(find.text('Support development'), findsNothing);
    await tester.leave();
  });

  testWidgets('the privacy policy is found by search and opens', (
    tester,
  ) async {
    final a = app(const SupportAsk());
    await tester.open(a, '/settings');
    await tester.enterText(find.byType(TextField), 'privacy');
    await tester.load();
    await tester.tapOn(find.text('About'));
    await tester.tapOn(find.text('Privacy policy'));
    expect(a.device.links, ['awani-dev.github.io/ascend/privacy/']);
    await tester.leave();
  });

  testWidgets('the settings always lead there', (tester) async {
    final a = app(const SupportAsk(isAnswered: true));
    await tester.open(a, '/settings', size: const Size(412, 2400));
    await tester.tapOn(find.text('Support development'));
    expect(find.textContaining('unlocks nothing in the app'), findsOneWidget);
    await tester.tapOn(find.text('Open Patreon'));
    expect(a.device.links, hasLength(1));
    await tester.leave();
  });
}
