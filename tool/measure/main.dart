/// Measures the app on a phone. `tool/measure/measure.ps1` builds it, installs
/// it beside the real app and starts it once for each mode below.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:ascend/core/services.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/location/domain/location.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/main.dart' as app;
import 'package:flutter/scheduler.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as zones;

const _algiers = Place(
  point: GeoPoint(36.7525, 3.042),
  zoneId: 'Africa/Algiers',
  name: 'Algiers',
  arabicName: 'الجزائر',
  countryCode: 'DZ',
  source: LocationSource.city,
);

/// Shared with the script, which reads the results here. Some phones hide the
/// messages of apps.
const _folder = '/sdcard/Android/data/app.ascend.measure/files';

Future<void> main() async {
  final sinceMain = Stopwatch()..start();
  final mode = File('$_folder/mode.txt');
  switch (mode.existsSync() ? mode.readAsStringSync().trim() : null) {
    case 'seed':
      WidgetsFlutterBinding.ensureInitialized();
      final services = await AppServices.create(await openErrorLog());
      await services.settings.save(
        const AppSettings(onboarded: true, place: _algiers),
      );
      _done();
    case 'steps':
      await _steps();
      _done();
    case 'work':
      await _work();
      _done();
    case 'pages':
      WidgetsFlutterBinding.ensureInitialized();
      await app.main();
      await _pages();
      _done();
    default:
      WidgetsFlutterBinding.ensureInitialized();
      unawaited(
        WidgetsBinding.instance.waitUntilFirstFrameRasterized.then((_) {
          _say('main to first frame ${_ms(sinceMain)} ms');
          _done();
        }),
      );
      await app.main();
      _say('main to runApp ${_ms(sinceMain)} ms');
  }
}

final List<String> _lines = [];
void _say(String text) => _lines.add(text);

void _done() => unawaited(_write());

Future<void> _write() async {
  // Creates it too.
  await getExternalStorageDirectory();
  final partial = File('$_folder/partial.txt');
  await partial.writeAsString(_lines.join('\n'), flush: true);
  await partial.rename('$_folder/result.txt');
}

String _ms(Stopwatch watch) =>
    (watch.elapsedMicroseconds / 1000).toStringAsFixed(1);

/// What the app does before its first frame, one after the other.
Future<void> _steps() async {
  Future<void> step(String name, FutureOr<void> Function() run) async {
    final watch = Stopwatch()..start();
    await run();
    _say('$name ${_ms(watch)} ms');
  }

  await step('binding', WidgetsFlutterBinding.ensureInitialized);
  await step('support directory', getApplicationSupportDirectory);
  await step('support directory again', getApplicationSupportDirectory);
  await step('date formatting', initializeDateFormatting);
  await step('time zones', zones.initializeTimeZones);
  await step('one preference', () => SharedPreferencesAsync().getString('x'));
  final log = await openErrorLog();
  late AppServices services;
  await step('services', () async => services = await AppServices.create(log));
  await step('settings', () => services.settings.load());
  await step('background handle', () async {
    if (backgroundReplanHandle() case final handle?) {
      await services.device.registerBackground(handle);
    }
  });
}

/// How long the thread that draws is held up by heavier work.
Future<void> _work() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppServices.create(await openErrorLog());
  final AppServices(:quran, :cities, :athkar) = services;
  final settings = await services.settings.load();
  final work = <String, Future<void> Function()>{
    'surahs': quran.surahs,
    'segments': quran.segments,
    'Quran search': () => quran.search('قسورة'),
    'city search, one letter': () => cities.search('a'),
    'city search, a name': () => cities.search('paris'),
    'nearest city': () => cities.nearest(_algiers.point),
    'points for the globe': cities.points,
    'athkar search': () => athkar.search('الله'),
    'plan of reminders': services.replanner.run,
    'prayer times of a month': () async => services
        .scheduleFor(_algiers, settings)
        .days(services.zones.dateAt(DateTime.now().toUtc(), 'UTC'), 31)
        .toList(),
  };
  for (final MapEntry(key: name, value: run) in work.entries) {
    await run();
    final total = <double>[];
    final held = <double>[];
    for (var i = 0; i < 15; i++) {
      var longest = 0;
      final sinceTurn = Stopwatch()..start();
      final turns = Timer.periodic(Duration.zero, (_) {
        longest = math.max(longest, sinceTurn.elapsedMicroseconds);
        sinceTurn.reset();
      });
      final watch = Stopwatch()..start();
      await run();
      total.add(watch.elapsedMicroseconds / 1000);
      await Future<void>.delayed(const Duration(milliseconds: 4));
      turns.cancel();
      held.add(math.max(longest, sinceTurn.elapsedMicroseconds) / 1000);
    }
    _say(
      '$name: takes ${_share(total, 0.5)} ms, '
      'holds up drawing ${_share(held, 0.5)} ms',
    );
  }
}

String _share(List<double> values, double share) {
  final sorted = [...values]..sort();
  return sorted[((sorted.length - 1) * share).round()].toStringAsFixed(1);
}

/// Opens and scrolls the main pages, and times every frame.
Future<void> _pages() async {
  final frames = <FrameTiming>[];
  SchedulerBinding.instance.addTimingsCallback(frames.addAll);
  Future<void> wait(int ms) => Future.delayed(Duration(milliseconds: ms));

  void report(String name) {
    if (frames.isEmpty) return _say('$name: no frames');
    double ms(Duration duration) => duration.inMicroseconds / 1000;
    final build = [for (final f in frames) ms(f.buildDuration)];
    final raster = [for (final f in frames) ms(f.rasterDuration)];
    int over(double limit) => [
      for (final f in frames)
        if (ms(f.buildDuration) > limit || ms(f.rasterDuration) > limit) f,
    ].length;
    _say(
      '$name: ${frames.length} frames, '
      'build ${_share(build, 0.5)}/${_share(build, 0.9)}/'
      '${_share(build, 1)}, '
      'raster ${_share(raster, 0.5)}/${_share(raster, 0.9)}/'
      '${_share(raster, 1)}, '
      'over 8.3 ms ${over(8.3)}, over 16.7 ms ${over(16.7)}',
    );
    frames.clear();
  }

  // The timings of the last frames arrive up to a second later.
  Future<void> measure(String name, Future<void> Function() run) async {
    await wait(1200);
    frames.clear();
    await run();
    await wait(1200);
    report(name);
  }

  await wait(4000);
  final router = GoRouter.of(_elementsOf<NavigationBar>().first);
  await measure('home, at rest for 5 s', () => wait(5000));
  await measure('home, scrolling', _scroll);
  for (final (name, route) in [
    ('Quran', '/quran'),
    ('reading', '/read/2/1'),
    ('athkar', '/athkar'),
    ('morning athkar', '/read-athkar/morning'),
    ('alarms', '/alarms'),
    ('settings', '/settings'),
    ('month', '/month'),
    ('calendar', '/calendar'),
    ('moon', '/moon'),
    ('fasting plan', '/fasting'),
  ]) {
    await measure('$name, opening', () async => router.go(route));
    await measure('$name, scrolling', _scroll);
  }
  final memory = ProcessInfo.currentRss / 1024 / 1024;
  _say('memory in use ${memory.toStringAsFixed(0)} MB');
}

List<Element> _elementsOf<T extends Widget>() {
  final found = <Element>[];
  void visit(Element element) {
    if (element.widget is T) found.add(element);
    element.debugVisitOnstageChildren(visit);
  }

  WidgetsBinding.instance.rootElement?.visitChildren(visit);
  return found;
}

/// Down the page and back, as fast as a quick swipe.
Future<void> _scroll() async {
  ScrollPosition? longest;
  for (final element in _elementsOf<Scrollable>()) {
    final position =
        ((element as StatefulElement).state as ScrollableState).position;
    if (position.axis != Axis.vertical || !position.hasContentDimensions) {
      continue;
    }
    if (position.maxScrollExtent >= (longest?.maxScrollExtent ?? 1)) {
      longest = position;
    }
  }
  if (longest == null) return;
  final from = longest.pixels;
  final to = math.min(longest.maxScrollExtent, from + 9000);
  final time = Duration(milliseconds: math.max(300, (to - from) ~/ 3));
  await longest.animateTo(to, duration: time, curve: Curves.easeInOut);
  await longest.animateTo(from, duration: time, curve: Curves.easeInOut);
}
