import 'package:ascend/core/providers.dart';
import 'package:ascend/core/result.dart';
import 'package:ascend/core/start_failed.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

void main() {
  final now = local('Africa/Algiers', 2026, 5, 7, 13);
  const gps = AppSettings(
    onboarded: true,
    place: Place(
      point: GeoPoint(48.8566, 2.3522),
      zoneId: 'Europe/Paris',
      name: 'Paris',
      countryCode: 'FR',
      source: LocationSource.gps,
    ),
  );

  testWidgets('a plan that fails once is tried again without a word', (
    tester,
  ) async {
    final app = TestApp(now: now)..scheduler.failures = 1;
    await tester.start(app);
    await tester.load(24);
    expect(app.scheduler.plans, isNotEmpty);
    expect(tester.container().read(planFailedProvider), isFalse);
    expect(app.services.log.read(), contains('refused the plan'));
    await tester.leave(3);
  });

  testWidgets('a plan that keeps failing is shown, and a tap retries', (
    tester,
  ) async {
    final app = TestApp(now: now)..scheduler.failures = 2;
    await tester.start(app);
    await tester.load(24);
    final card = find.text('Reminders and alarms could not be updated');
    await tester.scrollUntilVisible(card, 200);
    await tester.load(2);
    await tester.tap(card);
    await tester.load();
    expect(card, findsNothing);
    expect(app.scheduler.plans, isNotEmpty);
    await tester.leave(3);
  });

  testWidgets('damaged settings are told once', (tester) async {
    final app = TestApp(now: now)..store.lost = {'appearance'};
    await tester.start(app);
    expect(find.text('Some settings were damaged'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.load();
    expect(find.text('Some settings were damaged'), findsNothing);
    expect(app.store.lost, isEmpty);
    await tester.leave(3);
  });

  testWidgets('the alarms page says which alarms cannot ring', (tester) async {
    final app = TestApp(now: now);
    app.database.execute("INSERT INTO alarm VALUES ('bad', '{}')");
    await tester.open(app, '/alarms');
    final notice = find.textContaining('damaged and will not ring');
    expect(notice, findsOneWidget);
    await tester.tap(find.text('Delete damaged alarms'));
    await tester.load();
    expect(notice, findsNothing);
    expect(await app.services.alarms.damaged(), isEmpty);
    await tester.leave(3);
  });

  testWidgets('alarms that cannot be loaded are not shown as none', (
    tester,
  ) async {
    final app = TestApp(now: now);
    app.database.execute('DROP TABLE alarm');
    await tester.open(app, '/alarms');
    await tester.load(24);
    expect(
      find.textContaining('Your alarms could not be loaded'),
      findsOneWidget,
    );
    expect(find.text('Suggestions'), findsNothing);
    await tester.leave(3);
  });

  testWidgets('a backup that cannot be saved says so', (tester) async {
    final app = TestApp(now: now)..files.isFull = true;
    await tester.open(app, '/section/data');
    await tester.tap(find.text('Back up'));
    await tester.load();
    expect(find.text('The backup could not be saved.'), findsOneWidget);
    await tester.leave(3);
  });

  group('travelling', () {
    testWidgets('is checked without asking for the permission', (tester) async {
      final app = TestApp(now: now, settings: gps);
      await tester.start(app);
      expect(app.locator.asked, isNotEmpty);
      expect(app.locator.asked, everyElement(isFalse));
      await tester.leave(3);
    });

    testWidgets('into another country points to the method', (tester) async {
      final app = TestApp(
        now: now,
        settings: gps.copyWith(autoUpdateLocation: true),
      );
      app.locator.result = Ok((point: algiers.point, accuracyMeters: 50));
      await tester.start(app);
      expect(app.store.value.place, isNot(gps.place));
      expect(find.textContaining('You changed country'), findsOneWidget);
      await tester.tap(find.text('Open'));
      await tester.load();
      expect(find.text('Prayer time method'), findsWidgets);
      await tester.leave(3);
    });
  });

  testWidgets('an app that cannot start offers to try again', (tester) async {
    var attempts = 0;
    await tester.pumpWidget(
      StartFailedApp(
        log: TestApp(now: now).services.log,
        onRetry: () async => attempts++,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Ascend could not start'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(attempts, 1);
  });

  testWidgets('an added sound can be deleted', (tester) async {
    final app = TestApp(
      now: now,
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        customSounds: {'custom_1.mp3': 'Birds'},
      ),
    );
    await tester.open(app, '/section/alarms');
    await tester.scrollUntilVisible(find.text('Sound'), 200);
    await tester.tap(find.text('Sound'));
    await tester.load();
    await tester.tap(find.byTooltip('Delete: Birds'));
    await tester.load();
    expect(find.text('Delete Birds?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.load();
    expect(app.store.value.customSounds, isEmpty);
    expect(find.text('Birds'), findsNothing);
    await tester.leave(3);
  });
}
