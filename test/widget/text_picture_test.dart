import 'package:ascend/features/sharing/presentation/text_picture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a text of any length fits on every shape', (tester) async {
    for (final shape in PictureShape.values) {
      for (final length in [1, 40, 400]) {
        await tester.pumpWidget(
          MaterialApp(
            home: FittedBox(
              child: TextPicture(
                shape: shape,
                paper: Colors.white,
                backdrop: null,
                ink: Colors.black,
                textColor: Colors.black,
                align: TextAlign.center,
                size: 1,
                basmala: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                arabic: 'سُبْحَانَ ' * length,
                arabicStyle: const TextStyle(fontSize: 36, height: 1.9),
                latin: 'Subhan Allah ' * length,
                words: 'Glory be to Allah ' * length,
                wordsStyle: const TextStyle(fontSize: 17, height: 1.5),
                reward: 'Whoever says it is forgiven. ' * length,
                rewardStyle: const TextStyle(fontSize: 14, height: 1.5),
                source: 'A long note about the books ' * 20,
                proof: 'Sahih (authentic) · Muslim\nsunnah.com/muslim:597',
              ),
            ),
          ),
        );
        // An overflow would be an exception.
        expect(tester.takeException(), isNull, reason: '$shape $length');
        expect(
          tester.getSize(find.byType(TextPicture)),
          Size(PictureShape.width, shape.height),
        );
      }
    }
  });
}
