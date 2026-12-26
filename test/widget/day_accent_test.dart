import 'package:ascend/app.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/day_accent.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  test('each time of day has an accent, unlike the one before', () {
    expect(dayAccents.keys, Prayer.values);
    final seeds = dayAccents.values.toList();
    for (var i = 0; i < seeds.length; i++) {
      final a = Color(seeds[i]);
      final b = Color(seeds[(i + 1) % seeds.length]);
      final apart = (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs();
      expect(apart, greaterThan(0.2), reason: '$i');
      expect(1.05 / (a.computeLuminance() + 0.05), greaterThan(4.5));
    }
  });

  test('without a time, or switched off, the picked accent stays', () {
    const picked = AppearanceSettings(seedColor: 0xFF1F5FA8);
    expect(picked.at(Prayer.asr).seedColor, 0xFF1F5FA8);
    final day = picked.copyWith(followsDay: true);
    expect(day.at(null).seedColor, 0xFF1F5FA8);
    expect(day.at(Prayer.asr).seedColor, dayAccents[Prayer.asr]);
  });

  Future<void> open(
    WidgetTester tester,
    int hour, {
    int minute = 0,
    bool followsDay = true,
  }) async {
    tester.view
      ..physicalSize = const Size(599, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, hour, minute),
      settings: AppSettings(
        onboarded: true,
        place: algiers,
        appearance: AppearanceSettings(
          themeMode: AppThemeMode.light,
          followsDay: followsDay,
          dynamicColor: !followsDay,
        ),
      ),
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Color primary(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).first)).colorScheme.primary;

  testWidgets('the app takes the accent of the hour', (tester) async {
    for (final (hour, time) in [
      (2, Prayer.isha),
      (6, Prayer.fajr),
      (9, Prayer.sunrise),
      (14, Prayer.dhuhr),
      (17, Prayer.asr),
      (19, Prayer.maghrib),
      (23, Prayer.isha),
    ]) {
      await open(tester, hour);
      expect(
        primary(tester),
        AscendTheme.accent(dayAccents[time]!, Brightness.light).primary,
        reason: '$hour',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('only one thing sets the accent', (tester) async {
    await open(tester, 14, followsDay: false);
    final scaffold = tester.element(find.byType(Scaffold).first);
    final container = ProviderScope.containerOf(scaffold);
    AppearanceSettings look() => container.read(settingsProvider).appearance;
    GoRouter.of(scaffold).go('/section/appearance');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Gray'), findsNothing);
    await tester.tap(find.text('Colors of the day'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(look().followsDay, isTrue);
    expect(look().dynamicColor, isFalse);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Green').first),
      isSemantics(isSelected: false),
    );
    await tester.ensureVisible(find.bySemanticsLabel('Blue').first);
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('Blue').first);
    await tester.pump(const Duration(seconds: 1));
    expect(look().followsDay, isFalse);
    expect(look().seedColor, 0xFF1F5FA8);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
