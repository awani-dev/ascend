import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/athkar/data/sqlite_athkar_repository.dart';
import 'package:ascend/features/quran/data/sqlite_quran_repository.dart';
import 'package:ascend/features/quran/presentation/quran_actions.dart';
import 'package:ascend/features/sharing/presentation/text_picture.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/assets.dart';
import '../support/fakes.dart';
import '../support/tester.dart';

/// Saving, sharing, suggestions, shortcuts and the layout of wide windows.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final assets = shippedDatabases();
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
    app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      quran: SqliteQuranRepository(assets, openInMemoryUserDatabase()),
      athkar: SqliteAthkarRepository(assets, openInMemoryUserDatabase()),
    );
    await tester.start(app, size: size);
    return GoRouter.of(tester.element(find.byType(Scaffold).first));
  }

  testWidgets('a topic unfolds, and a saved chapter moves up', (tester) async {
    final router = await start(tester);
    router.go('/athkar');
    await tester.load();
    expect(find.text('For travel'), findsNothing);
    await tester.tapOn(find.text('Travel'));
    await tester.tapOn(find.text('For travel'));
    await tester.tap(find.byTooltip('Save these athkar'));
    await tester.load();
    expect(await app.services.athkar.savedCategories(), ['ch97']);
    expect(find.byTooltip('Remove from saved'), findsOneWidget);
    await tester.pageBack();
    await tester.load();
    // Still in its topic, and among the saved ones further up.
    expect(find.text('For travel'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 2000));
    await tester.load();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('For travel'), findsOneWidget);
    await tester.leave(6);
  });

  testWidgets('a dhikr, a verse and a day can be shared', (tester) async {
    final router = await start(tester);
    router.go('/read-athkar/ch97');
    await tester.load();
    final dhikr = (await tester.runAsync(
      () => app.services.athkar.items('ch97'),
    ))!.first;
    // In reach on every page, however long the text.
    expect(find.byTooltip('Share or save as an image').hitTestable(), findsOne);
    await tester.tap(find.byTooltip('Share').hitTestable());
    expect(shared.single, startsWith(dhikr.arabic));
    expect(shared.single, contains(dhikr.translation));
    expect(shared.single, endsWith(dhikr.sourceEnglish ?? dhikr.source));

    router.go('/read/112/1');
    await tester.load();
    await tester.tap(find.byTooltip('Share').hitTestable().first);
    await tester.load();
    expect(shared.last, contains('\n(الإخلاص 1)\n\nSay, "He is Allāh'));
    expect(
      shared.last,
      endsWith('(Noor International Center · QuranEnc.com 1.1.2)'),
    );

    router.go('/');
    await tester.load();
    await tester.openWholeDay();
    await tester.tapOn(find.text('Share'));
    expect(shared.last, startsWith('Prayer times · Algiers\n'));
    expect(shared.last, contains('Asr: 15:45'));
    await tester.leave(6);
  });

  testWidgets('a hadith says how sure it is, and leads to its source', (
    tester,
  ) async {
    final router = await start(tester);
    router.go('/read-athkar/ch97');
    await tester.load();
    await tester.drag(find.byType(ListView), const Offset(0, -3000));
    await tester.load();
    await tester.tapOn(find.byTooltip('Open the source in the browser'));
    final item = (await tester.runAsync(
      () => app.services.athkar.items('ch97'),
    ))!.first;
    expect(app.device.links, [item.reference!.link]);
    expect(find.textContaining('Sahih (authentic) · '), findsWidgets);

    app.device.hasBrowser = false;
    await tester.tapOn(find.byTooltip('Open the source in the browser'));
    expect(find.text('No app on this phone can open the link.'), findsOne);

    // What is from the Quran leads to the verse in the app.
    router.go('/read-athkar/ch136');
    await tester.load();
    await tester.tapOn(find.text('Al-Baqarah 2:127').first);
    expect(router.state.uri.path, '/read/2/127');
  });

  testWidgets('a verse becomes an image to share or save', (tester) async {
    final router = await start(tester);
    // The longest verse.
    router.go('/read/2/282');
    await tester.load();
    Future<void> make(String shape, String action) async {
      await tester.tapOn(find.byTooltip('Share or save as an image').first);
      await tester.tapOn(find.byTooltip(shape));
      await tester.tapOn(find.text(action));
      // The drawing is done outside the clock of the test.
      await tester.load();
      await tester.load();
    }

    /// Width and height as a PNG file states them.
    (int, int) size(Uint8List png) {
      final data = ByteData.sublistView(png);
      return (data.getUint32(16), data.getUint32(20));
    }

    await make('Square', 'Share');
    expect(size(app.device.sharedFiles['ascend.png']!), (1080, 1080));
    await tester.tapOn(find.byTooltip('Story'));
    await tester.tapOn(find.text('Save'));
    await tester.load();
    await tester.load();
    expect(size(app.files.saved['ascend.png']!), (1080, 1920));
    expect(find.text('Saved'), findsOne);

    app.files.isFull = true;
    await make('Portrait', 'Save');
    expect(find.textContaining('The phone may be full.'), findsOne);
  });

  testWidgets('an image has colours, a font, a side and a size', (
    tester,
  ) async {
    final router = await start(tester);
    router.go('/read/3/1');
    await tester.load();
    // A short verse is in the middle of its page.
    expect(tester.getCenter(find.byType(AyahActions)).dx, 206);

    await tester.tapOn(find.byTooltip('Share or save as an image').first);
    TextPicture picture() => tester.widget(find.byType(TextPicture));
    Size words() => tester.getSize(
      find.descendant(
        of: find.byType(TextPicture),
        matching: find.textContaining('الٓمٓ', findRichText: true),
      ),
    );
    expect(picture().basmala, isNotNull);
    expect(picture().arabic, 'الٓمٓ');
    final before = words();

    // The ground is above the text, with the same names. Black and white are
    // two grounds, but one text that takes the one that can be read.
    for (final ground in ['Blue', 'Yellow', 'Orange', 'White', 'Black']) {
      await tester.tapOn(find.bySemanticsLabel(ground).first);
      for (final color in ['Blue', 'Yellow', 'Brown', 'Monochrome']) {
        await tester.tapOn(find.bySemanticsLabel(color).last);
        final (light, dark) = (
          picture().paper.computeLuminance(),
          picture().textColor.computeLuminance(),
        );
        expect(
          (max(light, dark) + 0.05) / (min(light, dark) + 0.05),
          greaterThanOrEqualTo(4.5),
          reason: '$color on $ground',
        );
      }
    }
    expect(picture().paper, Colors.black);

    await tester.tapOn(find.bySemanticsLabel('Noto Naskh Arabic'));
    expect(picture().arabicStyle.fontFamily, 'NotoNaskhArabic');
    await tester.tapOn(find.byTooltip('Align right'));
    expect(picture().align, TextAlign.right);
    await tester.tapAt(tester.getRect(find.byType(Slider)).centerLeft);
    await tester.load();
    expect(picture().size, lessThan(1));
    expect(words().height, lessThan(before.height));
  });

  testWidgets('an image tells the reward and may have a picture behind it', (
    tester,
  ) async {
    final router = await start(tester);
    TextPicture picture() => tester.widget(find.byType(TextPicture));
    Future<void> open(String counter) async {
      router.go('/tasbeeh/$counter');
      await tester.load();
      await tester.tapOn(find.byTooltip('Share or save as an image'));
    }

    // What the Prophet did is no reward.
    await open('istighfar');
    expect(picture().reward, isNull);
    expect(find.text('Reward'), findsNothing);
    await tester.tapAt(const Offset(200, 20));
    await tester.load();

    await open('subhanWaBihamdih');
    expect(picture().reward, contains('sins are wiped away'));
    await tester.tapOn(find.text('Reward'));
    expect(picture().reward, isNull);

    final own = find.bySemanticsLabel('Your own picture');
    app.files.picture = Uint8List.fromList(utf8.encode('no picture'));
    await tester.tapOn(own);
    expect(find.textContaining('could not be opened'), findsOne);
    expect(picture().backdrop, isNull);

    app.files.picture = File('test/widget/goldens/home_light.png')
        .readAsBytesSync();
    await tester.tapOn(own);
    expect(find.textContaining('could not be opened'), findsNothing);
    expect(picture().backdrop, isNotNull);
    expect(picture().paper, picture().backdrop!.paper);
    // None chosen, as before.
    app.files.picture = null;
    await tester.tapOn(own);
    expect(picture().backdrop, isNotNull);
    await tester.tapOn(find.bySemanticsLabel('Blue').first);
    expect(picture().backdrop, isNull);
    await tester.leave(6);
  });

  testWidgets('the times of a period can be saved to print or for a calendar', (
    tester,
  ) async {
    final router = await start(tester);
    router.go('/month');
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

    final march = await save(
      'March 2026',
      'PDF to print',
      'ascend-2026-03-01_2026-03-31.pdf',
    );
    expect(march, startsWith('%PDF'));
    expect(march, contains('/Count 1 '));
    final year = await save(
      '2026',
      'PDF to print',
      'ascend-2026-01-01_2026-12-31.pdf',
    );
    expect(year, contains('/Count 12 '));
    // It is Ramadan already.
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
      ('tasbeeh', 'Dhikr counter'),
      ('widget/day', 'Home screen widget'),
    ]) {
      await tester.binding.handlePushRoute('ascend://open/$page');
      await tester.load();
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(title)),
        findsWidgets,
      );
      await tester.binding.handlePopRoute();
      await tester.load();
      expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
      expect(find.text('Asr'), findsWidgets);
    }
    // A link that leads nowhere shows the prayers and no error page.
    await tester.binding.handlePushRoute('ascend://open/nowhere');
    await tester.load();
    expect(find.byType(NavigationBar).hitTestable(), findsOneWidget);
    await tester.leave(6);
  });

  testWidgets('wide windows have the pages beside the content', (tester) async {
    final router = await start(tester, size: const Size(1000, 700));
    expect(find.byType(NavigationBar), findsNothing);
    final rail = find.byType(NavigationRail);
    for (final (label, path) in [
      ('Quran', '/quran'),
      ('Athkar', '/athkar'),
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
      ...[
        '/',
        '/quran',
        '/athkar',
        '/alarms',
        '/settings',
        '/calendar',
        '/fasting',
      ],
      ...['/month', '/moon', '/qibla', '/tasbeeh', '/tasbeeh/beforeSleep'],
      ...['/read-athkar/morning', '/read/2/255', '/read'],
      '/section/notifications',
    ]) {
      router.go(path);
      await tester.load();
      expect(tester.takeException(), isNull, reason: path);
    }
    await tester.leave(6);
  });
}
