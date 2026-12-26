import 'package:ascend/app.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/fonts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';
import '../support/tester.dart';

/// The font chosen in the settings is the font of every word that is not
/// Arabic. Arabic to read has fonts of its own there.
void main() {
  setUpAll(initializeDateFormatting);

  testWidgets('every page is in the chosen font', (tester) async {
    tester.useWindow(const Size(599, 2000));
    final app = TestApp(
      now: local('Africa/Algiers', 2026, 3, 10, 13),
      settings: const AppSettings(
        onboarded: true,
        place: algiers,
        appearance: AppearanceSettings(interfaceFont: InterfaceFont.lora),
      ),
    );
    await tester.pumpWidget(app.wrap(const AscendApp()));
    await tester.pump();
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    final latin = RegExp('[A-Za-z0-9]');
    for (final path in [
      ...['/', '/day', '/month', '/calendar', '/moon', '/qibla', '/fasting'],
      ...['/quran', '/athkar', '/alarms', '/settings', '/location'],
      ...['/tasbeeh', '/tasbeeh/afterPrayer', '/section/appearance'],
      ...['/zad', '/zad/hifz', '/zad/milestones', '/reliability'],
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
            expect(style.fontFamily, 'Lora', reason: '"$text" on $path');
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
}
