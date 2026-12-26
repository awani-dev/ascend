import 'package:ascend/app.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(() async {
    for (final font in ['Lexend', 'Inter']) {
      await (FontLoader(
        font,
      )..addFont(rootBundle.load('assets/fonts/$font-Variable.ttf'))).load();
    }
  });

  Widget page(double width, {required bool isSeen}) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: TickerMode(
        enabled: isSeen,
        child: EaseSize(
          alignment: Alignment.topLeft,
          child: SizedBox(width: width, height: 20, child: const _Counted()),
        ),
      ),
    ),
  );
  double shown(WidgetTester tester) =>
      tester.getSize(find.byType(EaseSize)).width;

  testWidgets('a size eases while it is seen', (tester) async {
    await tester.pumpWidget(page(100, isSeen: true));
    await tester.pumpWidget(page(200, isSeen: true));
    await tester.pump(const Duration(milliseconds: 60));
    expect(shown(tester), inExclusiveRange(100, 200));
    await tester.pumpAndSettle();
    expect(shown(tester), 200);
  });

  testWidgets('what grew out of sight is whole when seen again', (
    tester,
  ) async {
    _Counted.states = 0;
    await tester.pumpWidget(page(100, isSeen: true));
    await tester.pumpWidget(page(100, isSeen: false));
    await tester.pumpWidget(page(200, isSeen: false));
    await tester.pumpWidget(page(200, isSeen: true));
    expect(shown(tester), 200);
    expect(_Counted.states, 1, reason: 'the content keeps its state');
  });

  testWidgets('another font does not cut off the time of an alarm', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(377, 831)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));
    app.device.has24Hours = false;
    await app.services.alarms.save(
      const Alarm(id: AlarmId('a'), offset: Minutes(222)),
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    final bar = tester.element(find.byType(NavigationBar));
    final router = GoRouter.of(bar);
    final settings = ProviderScope.containerOf(bar)
        .read(settingsProvider.notifier);
    Future<void> choose(InterfaceFont font) => settings.change(
      (s) => s.copyWith(appearance: s.appearance.copyWith(interfaceFont: font)),
    );
    await choose(InterfaceFont.lexend);
    router.go('/alarms');
    await settle();
    expect(find.text('3 hours 42 minutes before Fajr'), findsOneWidget);
    router.go('/settings');
    await settle();
    await choose(InterfaceFont.inter);
    await settle();
    router.go('/alarms');
    await tester.pump();
    final time = find.textContaining('1:18');
    final sizer = find.ancestor(of: time, matching: find.byType(EaseSize));
    expect(
      tester.getRect(sizer).right,
      greaterThanOrEqualTo(tester.getRect(time).right),
    );
    expect(tester.getSize(sizer).height, tester.getSize(time).height);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}

class _Counted extends StatefulWidget {
  const new();
  static int states = 0;

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  void initState() {
    super.initState();
    _Counted.states++;
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
