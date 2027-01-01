import 'package:ascend/core/controls/connected_buttons.dart';
import 'package:ascend/core/row_group.dart';
import 'package:ascend/core/wavy_progress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget page(Widget child, {bool isStill = false}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: isStill),
      child: Scaffold(body: child),
    ),
  );

  testWidgets('waves move in every state, but not with reduced motion', (
    tester,
  ) async {
    for (final value in [0.0, 0.01, 0.5, 0.97, 1.0]) {
      for (final isStill in [false, true]) {
        await tester.pumpWidget(
          page(
            Column(
              children: [
                WavyLine(
                  value: value,
                  color: Colors.black,
                  trackColor: Colors.grey,
                ),
                WavyRing(value: value),
              ],
            ),
            isStill: isStill,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(milliseconds: 700));
        expect(tester.takeException(), isNull, reason: '$value');
        expect(
          tester.hasRunningAnimations,
          value == 0.5 && !isStill,
          reason: '$value, still: $isStill',
        );
      }
    }
  });

  testWidgets('connected buttons tell which one is chosen', (tester) async {
    final semantics = tester.ensureSemantics();
    var chosen = 1;
    await tester.pumpWidget(
      page(
        StatefulBuilder(
          builder: (_, setState) => ConnectedButtons(
            options: const [(1, 'One'), (2, 'Two')],
            value: chosen,
            onChanged: (value) => setState(() => chosen = value),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(chosen, 2);
    for (final (name, isChosen) in [('One', false), ('Two', true)]) {
      expect(
        tester.getSemantics(find.text(name)),
        isSemantics(
          label: name,
          isButton: true,
          hasTapAction: true,
          hasCheckedState: true,
          isChecked: isChosen,
          isInMutuallyExclusiveGroup: true,
        ),
      );
    }
    semantics.dispose();
  });

  testWidgets('the corners of a row open under the finger', (tester) async {
    await tester.pumpWidget(
      page(
        const RowGroup(
          children: [
            SizedBox(height: 56, child: Text('a')),
            SizedBox(height: 56, child: Text('b')),
          ],
        ),
      ),
    );
    Radius corner() =>
        (tester
                    .widget<Material>(
                      find.ancestor(
                        of: find.text('b'),
                        matching: find.descendant(
                          of: find.byType(RowGroup),
                          matching: find.byType(Material),
                        ),
                      ),
                    )
                    .borderRadius!
                as BorderRadius)
            .topLeft;
    expect(corner(), const Radius.circular(4));
    final touch = await tester.startGesture(tester.getCenter(find.text('b')));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(seconds: 1));
    expect(corner(), const Radius.circular(16));
    await touch.moveBy(const Offset(0, 40));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(corner(), const Radius.circular(4));
    await touch.up();
  });
}
