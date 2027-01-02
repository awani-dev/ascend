import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The Android widgets are drawn outside Flutter, so their sources are checked.
void main() {
  const main = 'packages/ascend_native/android/src/main';
  final views = [
    for (final name in ['WidgetViews', 'WidgetParts'])
      File('$main/kotlin/app/ascend/bridge/$name.kt').readAsStringSync(),
  ].join();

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

  test('both widgets can be customized from the home screen', () {
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:name=".WidgetSetupActivity"'));
    for (final name in ['next', 'day']) {
      final info = File('$main/res/xml/ascend_widget_$name.xml')
          .readAsStringSync();
      expect(info, contains('"app.ascend.bridge.WidgetSetupActivity"'));
      expect(info, contains('reconfigurable|configuration_optional'));
    }
  });
}
