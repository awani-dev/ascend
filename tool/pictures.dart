import 'dart:io';
import 'dart:ui' as ui;

import 'package:ascend/app.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/prayer_times/data/adhan_dart_calculator.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support/fakes.dart';
import '../test/support/tester.dart';

/// Draws pages into one picture. Run it through `tool/pictures.sh`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<String> words(String name) =>
      Platform.environment[name]!.split(' ').where((w) => w != '').toList();

  setUpAll(() async {
    await initializeDateFormatting();
    for (final (family, file) in [
      ('Cairo', 'assets/fonts/Cairo-Variable.ttf'),
      ('Inter', 'assets/fonts/Inter-Variable.ttf'),
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(file))).load();
    }
  });

  testWidgets('pictures', (tester) async {
    final size = Size(377, double.parse(words('HEIGHT').single));
    final pictures = <ui.Image>[];
    final [theme, scale, hour] = words('LOOK');
    final languages = words('LANGS');
    final pages = words('PAGES');
    for (final code in languages) {
      tester.useWindow(size, textScale: double.parse(scale));
      tester.view.padding = tester.view.viewPadding = const FakeViewPadding(
        top: 36,
        bottom: 20,
      );
      final app = TestApp(
        calculator: const AdhanDartCalculator(),
        now: local('Africa/Algiers', 2026, 3, 30, int.parse(hour)),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: AppLanguage.fromCode(code)),
          appearance: AppearanceSettings(
            themeMode: AppThemeMode.values.byName(theme),
          ),
          notifications: const NotificationSettings(
            iqamaOffsets: {Prayer.dhuhr: 20},
          ),
        ),
      );
      await app.services.alarms.save(
        const Alarm(id: AlarmId('a'), repeat: WeeklyRepeat({1, 2, 3, 4, 5})),
      );
      await tester.pumpWidget(app.wrap(const AscendApp()));
      await tester.load();
      final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
      for (final page in pages) {
        router.go(page == 'home' ? '/' : '/$page');
        await tester.load();
        expect(tester.takeException(), isNull, reason: '$code, $page');
        var node = tester.renderObject(find.byType(AscendApp));
        while (!node.isRepaintBoundary) {
          node = node.parent!;
        }
        final layer = node.debugLayer! as OffsetLayer;
        await tester.runAsync(
          () async => pictures.add(await layer.toImage(Offset.zero & size)),
        );
      }
      await tester.leave(6);
    }

    // A row for each language.
    const gap = 12.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawColor(Colors.grey, BlendMode.src);
    for (final (index, picture) in pictures.indexed) {
      canvas.drawImage(
        picture,
        Offset(
          index % pages.length * (size.width + gap),
          index ~/ pages.length * (size.height + gap),
        ),
        Paint(),
      );
    }
    await tester.runAsync(() async {
      final sheet = await recorder.endRecording().toImage(
        (pages.length * (size.width + gap)).round(),
        (languages.length * (size.height + gap)).round(),
      );
      final data = await sheet.toByteData(format: ui.ImageByteFormat.png);
      File('build/pictures.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
    });
  });
}
