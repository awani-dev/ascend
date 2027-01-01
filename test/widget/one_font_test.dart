import 'package:ascend/app.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// The fonts of the app, and those that the user adds.
void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('every page is in the chosen font', (tester) async {
    tester.useWindow(const Size(599, 2000));
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        appearance: AppearanceSettings(font: 'custom_1.ttf'),
        customFonts: {'custom_1.ttf': 'Mine'},
      ),
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await tester.pump();
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    final latin = RegExp('[A-Za-z0-9]');
    for (final path in [
      ...['/', '/day', '/month', '/calendar', '/moon', '/qibla'],
      ...['/alarms', '/settings', '/location', '/section/appearance'],
      '/reliability',
    ]) {
      router.go(path);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      var words = 0;
      for (final paragraph
          in tester.allRenderObjects.whereType<RenderParagraph>()) {
        void check(InlineSpan span, TextStyle inherited) {
          if (span is! TextSpan) return;
          final style = inherited.merge(span.style);
          final text = span.text ?? '';
          if (latin.hasMatch(text)) {
            words++;
            expect(
              style.fontFamily,
              'custom_1.ttf',
              reason: '"$text" on $path',
            );
          }
          for (final child in span.children ?? const <InlineSpan>[]) {
            check(child, style);
          }
        }

        check(paragraph.text, const TextStyle());
      }
      expect(words, greaterThan(0), reason: path);
    }
    await tester.leave();
  });

  testWidgets('a font is added, used, and deleted', (tester) async {
    final app = TestApp(now: local('Africa/Algiers', 2026, 3, 10, 13));
    await tester.open(app, '/section/appearance');
    String? used() =>
        Theme.of(tester.element(find.byType(Scaffold).first))
            .textTheme
            .bodyLarge!
            .fontFamily;
    expect(used(), 'Inter');

    // A file that is no font.
    app.files.isFull = true;
    await tester.tapOn(find.text('Font'));
    expect(find.text('Inter · Default'), findsOneWidget);
    await tester.tapOn(find.text('Add a font'));
    expect(find.textContaining('could not be added'), findsOneWidget);
    expect(app.store.value.customFonts, isEmpty);

    app.files
      ..isFull = false
      ..font = (id: 'custom_1.ttf', name: 'Mine');
    await tester.tapOn(find.text('Font'));
    await tester.tapOn(find.text('Add a font'));
    expect(app.store.value.customFonts, {'custom_1.ttf': 'Mine'});
    expect(used(), 'custom_1.ttf');
    await tester.tapOn(find.text('Inter · Default'));
    expect(used(), 'Inter');
    await tester.tapOn(find.text('Mine').last);
    expect(used(), 'custom_1.ttf');

    await tester.tapOn(find.byTooltip('Delete: Mine'));
    await tester.tapOn(find.text('Delete'));
    expect(app.store.value.customFonts, isEmpty);
    expect(app.store.value.appearance.font, isNull);
    expect(used(), 'Inter');
    await tester.leave(6);
  });

  testWidgets('Arabic and Urdu begin with Cairo', (tester) async {
    for (final language in AppLanguage.values) {
      final app = TestApp(
        now: local('Africa/Algiers', 2026, 3, 10, 13),
        settings: AppSettings(
          onboarded: true,
          place: algiers,
          display: DisplaySettings(language: language),
        ),
      );
      await tester.start(app);
      final style = Theme.of(tester.element(find.byType(Scaffold).first))
          .textTheme
          .bodyLarge!;
      expect(
        [style.fontFamily, ...?style.fontFamilyFallback],
        language.isRightToLeft ? ['Cairo', 'Inter'] : ['Inter', 'Cairo'],
        reason: language.name,
      );
      await tester.leave();
    }
  });
}
