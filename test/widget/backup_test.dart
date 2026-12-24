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

  Future<void> tapOnData(TestApp app, String label) async {
    view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(app.wrap(const AscendApp()));
    await settle();
    GoRouter.of(element(find.byType(NavigationBar))).go('/section/data');
    await settle();
    await tap(find.text(label));
    // Every action here ends with a message. A busy computer takes longer.
    for (var i = 0; i < 20 && !any(find.byType(SnackBar)); i++) {
      await settle();
    }
    await settle();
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
    await tester.tapOnData(other, 'Restore a backup');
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
    expect(find.text('That file is not an Ascend backup.'), findsOneWidget);
    expect(app.store.value, same(before));
    await tester.stop();
  });
}
