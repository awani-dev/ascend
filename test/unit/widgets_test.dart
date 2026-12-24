import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The Android widgets are drawn outside Flutter, so their sources are checked.
void main() {
  const main = 'packages/ascend_native/android/src/main';
  final views = File('$main/kotlin/app/ascend/bridge/WidgetViews.kt')
      .readAsStringSync();

  test('parts are added only where the old ones are removed first', () {
    // A launcher keeps the views of a widget when it is refreshed or resized.
    // Adding without removing piled every arrangement on the one before.
    expect(RegExp(r'\baddView\(').allMatches(views), hasLength(1));
    expect(
      views,
      contains(
        RegExp(r'removeAllViews\(view\)\s+parts\.forEach \{ addView\(view,'),
      ),
    );
  });
}
