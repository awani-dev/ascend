import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/floating_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the bar shows one name and tells screen readers all of them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (_, setState) => Scaffold(
            bottomNavigationBar: FloatingBar(
              destinations: const [
                (Glyph.clock, 'Prayers'),
                (Glyph.alarm, 'Alarms'),
              ],
              selectedIndex: index,
              onDestinationSelected: (i) => setState(() => index = i),
            ),
          ),
        ),
      ),
    );
    void expectOpen(String open, String other) {
      expect(find.text(open), findsOneWidget);
      expect(find.text(other), findsNothing);
      for (final name in [open, other]) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          isSemantics(
            label: name,
            isButton: true,
            hasTapAction: true,
            hasSelectedState: true,
            isSelected: name == open,
          ),
        );
      }
    }

    expectOpen('Prayers', 'Alarms');
    await tester.tap(find.byTooltip('Alarms'));
    await tester.pumpAndSettle();
    expectOpen('Alarms', 'Prayers');
    semantics.dispose();
  });
}
