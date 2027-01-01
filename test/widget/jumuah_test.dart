import 'package:ascend/core/time.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

void main() {
  WidgetController.hitTestWarningShouldBeFatal = true;

  TestApp app(int day, [NotificationSettings? notifications]) => TestApp(
    now: local('Africa/Algiers', 2026, 3, day, 10),
    settings: AppSettings(
      onboarded: true,
      place: algiers,
      notifications: notifications ?? const NotificationSettings(),
    ),
  );
  const fixed = NotificationSettings(
    iqamaTimes: {Prayer.dhuhr: MinuteOfDay(13 * 60 + 30)},
    jumuahAt: MinuteOfDay(13 * 60),
  );

  testWidgets('on Friday the next prayer is Jumu’ah, with its sermon', (
    tester,
  ) async {
    await tester.start(app(13, fixed));
    // The next prayer, and its row in the list.
    expect(find.text('Jumu’ah'), findsNWidgets(2));
    expect(find.text('Dhuhr'), findsNothing);
    expect(find.text('Sermon 13:00'), findsOneWidget);
    await tester.tapOn(find.text('Jumu’ah').last);
    expect(find.text('Jumu’ah on Fridays'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('any other day has Dhuhr, with its fixed iqama', (tester) async {
    await tester.start(app(12, fixed));
    expect(find.text('Dhuhr'), findsNWidgets(2));
    expect(find.text('Jumu’ah'), findsNothing);
    expect(find.text('Iqama 13:30'), findsOneWidget);
    await tester.leave();
  });

  testWidgets('it takes the reminders of Dhuhr until it has its own', (
    tester,
  ) async {
    final a = app(12);
    await tester.open(a, '/section/notifications', size: const Size(412, 1800));
    expect(find.text('Same as “Dhuhr”'), findsOneWidget);
    await tester.tapOn(find.text('Jumu’ah'));
    await tester.tapOn(find.text('When'));
    await tester.tapOn(find.text('45 min').first);
    expect(a.store.value.notifications.jumuahRule?.before, {15, 45});
    await tester.tapOn(find.text('Done'));
    await tester.goBack();
    expect(
      find.text('45 min before · 15 min before · At prayer time'),
      findsOneWidget,
    );
    await tester.tapOn(find.text('Jumu’ah'));
    await tester.tapOn(find.text('Use the settings of “Dhuhr”'));
    expect(a.store.value.notifications.jumuahRule, isNull);
    await tester.leave();
  });

  testWidgets('who prays at home turns it off', (tester) async {
    final a = app(13);
    await tester.open(a, '/section/iqama', size: const Size(412, 1400));
    await tester.tapOn(find.text('Sermon'));
    await tester.tapOn(find.text('Fixed time'));
    await tester.tapOn(find.text('Done'));
    expect(a.store.value.notifications.jumuahAt, const MinuteOfDay(13 * 60));
    expect(find.text('13:00'), findsOneWidget);
    await tester.tapOn(find.text('Jumu’ah on Fridays'));
    expect(find.text('Sermon'), findsNothing);
    await tester.go('/');
    expect(find.text('Dhuhr'), findsNWidgets(2));
    await tester.leave();
  });

  testWidgets('each prayer silences the phone in its own way', (tester) async {
    final a = app(12);
    await tester.open(a, '/section/doNotDisturb', size: const Size(412, 2400));
    await tester.tapOn(find.byType(Switch).first);
    expect(find.text('From the adhan, for 1 hour'), findsOneWidget);
    expect(
      find.text('10 minutes after the adhan, for 20 minutes'),
      findsNWidgets(5),
    );
    await tester.tapOn(find.text('Fajr'));
    await tester.tapOn(find.text('30 min'));
    await tester.tapOn(find.text('Done'));
    expect(
      find.text('10 minutes after the adhan, for 30 minutes'),
      findsOneWidget,
    );
    await tester.leave();
  });
}
