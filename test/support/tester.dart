import 'package:ascend/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

/// What most widget tests do with the app.
extension AppTester on WidgetTester {
  /// A window of this size until the test is over.
  void useWindow(Size size, {double textScale = 1}) {
    view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// Lets animations play. Some never end, so `pumpAndSettle` would not
  /// return.
  Future<void> settle([int steps = 8]) async {
    for (var i = 0; i < steps; i++) {
      await pump(const Duration(milliseconds: 120));
    }
  }

  /// [settle] with time for what really happens, such as reading a file.
  Future<void> load([int steps = 8]) async {
    for (var i = 0; i < steps; i++) {
      await runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await pump(const Duration(milliseconds: 120));
    }
  }

  Future<void> start(
    TestApp app, {
    Size size = const Size(412, 915),
    double textScale = 1,
  }) async {
    useWindow(size, textScale: textScale);
    await pumpWidget(app.wrap(const AscendApp()));
    await load();
  }

  /// Starts [app] and opens the page at [path].
  Future<void> open(
    TestApp app,
    String path, {
    Size size = const Size(412, 915),
    double textScale = 1,
  }) async {
    await start(app, size: size, textScale: textScale);
    await go(path);
  }

  Future<void> go(String path) async {
    GoRouter.of(element(find.byType(Scaffold).first)).go(path);
    await load();
  }

  Future<void> tapOn(Finder target) async {
    await ensureVisible(target);
    await load(3);
    await tap(target);
    await load();
  }

  /// Home shows the five prayers. This opens the page with the whole day.
  Future<void> openWholeDay() => tapOn(find.byTooltip('See the whole day'));

  /// From a page that was opened from home, back to it.
  Future<void> goBack() => tapOn(find.byType(BackButton).hitTestable());

  /// Leaves the app, and lets the timers run out that it started.
  Future<void> leave([int seconds = 1]) async {
    await pumpWidget(const SizedBox());
    await pump(Duration(seconds: seconds));
  }
}
