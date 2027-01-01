import 'dart:io';
import 'dart:typed_data';

import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

extension on WidgetTester {
  Future<void> openData(TestApp app) => open(app, '/section/data');

  /// Taps something that ends with a message. A busy computer takes longer.
  Future<void> tapAndWait(Finder target) async {
    await tap(target);
    for (var i = 0; i < 20 && !any(find.byType(SnackBar)); i++) {
      await load();
    }
    await load();
  }

  Future<void> tapOnData(TestApp app, String label, {String? confirm}) async {
    await openData(app);
    if (confirm == null) return await tapAndWait(find.text(label));
    await tap(find.text(label));
    await load();
    await tapAndWait(find.widgetWithText(FilledButton, confirm));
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
        notifications: const NotificationSettings().withBell(
          day,
          Prayer.asr,
          BellMode.vibrate,
          today: day,
        ),
      ),
    )..device.icon = icon;
    await tester.runAsync(() async {
      await old.files.sounds.write({
        'custom_1.mp3': Uint8List.fromList([1, 2, 3]),
      });
      await old.services.alarms.save(
        const Alarm(
          id: AlarmId('a'),
          soundId: 'custom_1.mp3',
          repeat: YearlyRepeat(1, {9, 10}, isHijri: true),
        ),
      );
    });
    await tester.tapOnData(old, 'Back up');
    expect(find.text('Backup saved'), findsOneWidget);
    await tester.leave();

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
    expect(File(other.files.sounds.path(alarm.soundId)).readAsBytesSync(), [
      ...[1, 2, 3],
    ]);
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
    await tester.load();
    expect(other.scheduler.plans.last.alarms, isNotEmpty);
    await tester.leave();
  });

  testWidgets('a file that is no backup changes nothing', (tester) async {
    final app = TestApp(now: now);
    app.files.file = 'x';
    await tester.openData(app);
    final before = app.store.value;
    await tester.tapAndWait(find.text('Restore a backup'));
    expect(
      find.textContaining('This file cannot be restored.'),
      findsOneWidget,
    );
    expect(app.store.value, same(before));
    await tester.leave();
  });

  testWidgets('a restore says what the file holds, and can be undone', (
    tester,
  ) async {
    final old = TestApp(now: now);
    await tester.runAsync(
      () => old.services.alarms.save(const Alarm(id: AlarmId('old'))),
    );
    await tester.tapOnData(old, 'Back up');
    await tester.leave();

    final app = TestApp(
      now: now.add(const Duration(days: 30)),
      settings: const AppSettings(onboarded: true, place: newYork),
    );
    app.files.file = old.files.file;
    await tester.runAsync(
      () => app.services.alarms.save(const Alarm(id: AlarmId('new'))),
    );
    Future<String> alarm() async =>
        (await app.services.alarms.all()).single.id.value;

    await tester.openData(app);
    final before = app.store.value.toJson();
    await tester.tap(find.text('Restore a backup'));
    await tester.load();
    expect(find.textContaining('from Thursday, May 7, 2026'), findsOneWidget);
    expect(find.textContaining('Alarms: 1'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.load();
    expect(await alarm(), 'new');
    expect(app.store.value.toJson(), before);

    await tester.tap(find.text('Restore a backup'));
    await tester.load();
    await tester.tapAndWait(find.text('Restore'));
    expect(await alarm(), 'old');
    expect(app.store.value.place, algiers);
    await tester.tap(find.text('Undo'));
    await tester.load();
    await tester.load();
    expect(await alarm(), 'new');
    expect(app.store.value.toJson(), before);
    expect(find.text('Undo restore or reset'), findsNothing);
    await tester.leave();
  });

  testWidgets('a restore that cannot be saved changes nothing', (tester) async {
    final old = TestApp(now: now);
    await tester.runAsync(
      () => old.services.alarms.save(const Alarm(id: AlarmId('old'))),
    );
    await tester.tapOnData(old, 'Back up');
    await tester.leave();

    final app = TestApp(
      now: now,
      settings: const AppSettings(onboarded: true, place: newYork),
    );
    app.files.file = old.files.file;
    await tester.runAsync(
      () => app.services.alarms.save(const Alarm(id: AlarmId('new'))),
    );
    await tester.openData(app);
    // Taking it back cannot be saved either.
    app.store.failures = 2;
    await tester.tap(find.text('Restore a backup'));
    await tester.load();
    await tester.tapAndWait(find.text('Restore'));
    expect(find.textContaining('Nothing was changed'), findsOneWidget);
    expect((await app.services.alarms.all()).single.id.value, 'new');
    expect(app.store.value.place, newYork);
    expect(tester.container().read(settingsProvider).place, newYork);
    await tester.leave();
  });

  testWidgets('a reset can be undone for a week', (tester) async {
    const settings = AppSettings(
      onboarded: true,
      place: algiers,
      notifications: NotificationSettings(vibrateOnly: true),
    );
    final app = TestApp(now: now, settings: settings);
    Future<void> reset() async {
      await tester.tap(find.text('Reset settings'));
      await tester.load();
      expect(find.textContaining('Your time corrections'), findsOneWidget);
      await tester.tapAndWait(
        find.widgetWithText(FilledButton, 'Reset settings'),
      );
      expect(app.store.value.notifications.vibrateOnly, isFalse);
      expect(app.store.value.place, algiers);
    }

    await tester.openData(app);
    final before = app.store.value.toJson();
    await reset();
    await tester.tap(find.text('Undo restore or reset'));
    await tester.load();
    await tester.tapAndWait(find.widgetWithText(FilledButton, 'Undo'));
    expect(app.store.value.toJson(), before);

    await reset();
    await tester.leave();
    app.clock.now = now.add(const Duration(days: 8));
    await tester.openData(app);
    expect(find.text('Undo restore or reset'), findsNothing);
    expect(await tester.runAsync(app.files.readBefore), isNull);
    await tester.leave();
  });
}
