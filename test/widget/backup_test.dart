import 'dart:io';
import 'dart:typed_data';

import 'package:ascend/app.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/fasting/domain/fasting.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

extension on WidgetTester {
  /// Files need real time to be read and written.
  Future<void> settle() async {
    for (var i = 0; i < 8; i++) {
      await runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> openData(TestApp app) async {
    view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(app.wrap(const AscendApp()));
    await settle();
    GoRouter.of(element(find.byType(NavigationBar))).go('/section/data');
    await settle();
  }

  /// Taps something that ends with a message. A busy computer takes longer.
  Future<void> tapAndWait(Finder target) async {
    await tap(target);
    for (var i = 0; i < 20 && !any(find.byType(SnackBar)); i++) {
      await settle();
    }
    await settle();
  }

  Future<void> tapOnData(TestApp app, String label, {String? confirm}) async {
    await openData(app);
    if (confirm == null) return await tapAndWait(find.text(label));
    await tap(find.text(label));
    await settle();
    await tapAndWait(find.widgetWithText(FilledButton, confirm));
  }

  Future<void> stop() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 1));
  }
}

void main() {
  final now = local('Africa/Algiers', 2026, 5, 7, 13);
  final day = CivilDate(2026, 5, 7);

  testWidgets('a new phone gets everything back', (tester) async {
    final icon = AppIcon.values.last;
    final old = TestApp(
      now: now,
      settings: AppSettings(
        onboarded: true,
        place: algiers,
        customSounds: const {'custom_1.mp3': 'Birds', 'custom_2.mp3': 'Gone'},
        fasting: const FastingSettings(
          plan: FastingPlan(
            days: {FastDay.whiteDays},
            weekdays: {DateTime.monday},
          ),
        ),
        notifications: const NotificationSettings().withBell(
          day,
          Prayer.asr,
          BellMode.vibrate,
          today: day,
        ),
      ),
    )..device.icon = icon;
    await tester.runAsync(() async {
      await old.files.writeSounds({
        'custom_1.mp3': Uint8List.fromList([1, 2, 3]),
      });
      await old.services.alarms.save(
        const Alarm(
          id: AlarmId('a'),
          soundId: 'custom_1.mp3',
          repeat: YearlyRepeat(1, {9, 10}, isHijri: true),
        ),
      );
      await old.services.fasting.save((day: day, fasting: true));
    });
    await tester.tapOnData(old, 'Back up');
    expect(find.text('Backup saved'), findsOneWidget);
    await tester.stop();

    final other = TestApp(
      now: now,
      settings: const AppSettings(
        onboarded: true,
        place: newYork,
        customSounds: {'custom_9.mp3': 'Mine'},
      ),
    );
    other.files.file = old.files.file;
    await tester.tapOnData(other, 'Restore a backup', confirm: 'Restore');
    expect(find.text('Backup restored'), findsOneWidget);
    final alarm = (await other.services.alarms.all()).single;
    expect((alarm.repeat as YearlyRepeat).days, {9, 10});
    expect(File(other.files.soundPath(alarm.soundId)).readAsBytesSync(), [
      ...[1, 2, 3],
    ]);
    expect((await other.services.fasting.latest())?.fasting, isTrue);
    // The sounds that were on this phone stay. One without a file is dropped.
    expect(other.store.value.customSounds, {
      'custom_9.mp3': 'Mine',
      'custom_1.mp3': 'Birds',
    });
    expect(
      other.store.value.toJson()..remove('customSounds'),
      old.store.value.toJson()..remove('customSounds'),
    );
    expect(other.device.icon, icon);
    // The alarms are planned again shortly after.
    await tester.settle();
    expect(other.scheduler.plans.last.alarms, isNotEmpty);
    await tester.stop();
  });

  testWidgets('a file that is no backup changes nothing', (tester) async {
    final app = TestApp(now: now);
    app.files.file = 'x';
    final before = app.store.value;
    await tester.tapOnData(app, 'Restore a backup');
    expect(
      find.textContaining('This file cannot be restored.'),
      findsOneWidget,
    );
    expect(app.store.value, same(before));
    await tester.stop();
  });

  testWidgets('a restore says what the file holds, and can be undone', (
    tester,
  ) async {
    final old = TestApp(now: now);
    await tester.runAsync(
      () => old.services.alarms.save(const Alarm(id: AlarmId('old'))),
    );
    await tester.tapOnData(old, 'Back up');
    await tester.stop();

    final app = TestApp(
      now: now.add(const Duration(days: 30)),
      settings: const AppSettings(onboarded: true, place: newYork),
    );
    app.files.file = old.files.file;
    await tester.runAsync(
      () => app.services.alarms.save(const Alarm(id: AlarmId('new'))),
    );
    final before = app.store.value.toJson();
    Future<String> alarm() async =>
        (await app.services.alarms.all()).single.id.value;

    await tester.openData(app);
    await tester.tap(find.text('Restore a backup'));
    await tester.settle();
    expect(find.textContaining('from Thursday, May 7, 2026'), findsOneWidget);
    expect(find.textContaining('Alarms: 1 · Bookmarks: 0'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.settle();
    expect(await alarm(), 'new');
    expect(app.store.value.toJson(), before);

    await tester.tap(find.text('Restore a backup'));
    await tester.settle();
    await tester.tapAndWait(find.text('Restore'));
    expect(await alarm(), 'old');
    expect(app.store.value.place, algiers);
    await tester.tap(find.text('Undo'));
    await tester.settle();
    await tester.settle();
    expect(await alarm(), 'new');
    expect(app.store.value.toJson(), before);
    expect(find.text('Undo restore or reset'), findsNothing);
    await tester.stop();
  });

  testWidgets('a reset can be undone for a week', (tester) async {
    const settings = AppSettings(
      onboarded: true,
      place: algiers,
      fasting: FastingSettings(plan: FastingPlan(weekdays: {DateTime.monday})),
      notifications: NotificationSettings(vibrateOnly: true),
    );
    final app = TestApp(now: now, settings: settings);
    Future<void> reset() async {
      await tester.tap(find.text('Reset settings'));
      await tester.settle();
      expect(find.textContaining('Your fasting plan'), findsOneWidget);
      await tester.tapAndWait(
        find.widgetWithText(FilledButton, 'Reset settings'),
      );
      expect(app.store.value.fasting.plan.weekdays, isEmpty);
      expect(app.store.value.notifications.vibrateOnly, isFalse);
      expect(app.store.value.place, algiers);
    }

    await tester.openData(app);
    await reset();
    await tester.tap(find.text('Undo restore or reset'));
    await tester.settle();
    await tester.tapAndWait(find.widgetWithText(FilledButton, 'Undo'));
    expect(app.store.value.toJson(), settings.toJson());

    await reset();
    await tester.stop();
    app.clock.now = now.add(const Duration(days: 8));
    await tester.openData(app);
    expect(find.text('Undo restore or reset'), findsNothing);
    expect(await tester.runAsync(app.files.readBefore), isNull);
    await tester.stop();
  });
}
