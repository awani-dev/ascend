import 'dart:io';

import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the manifest declares the page of every shortcut and widget', () {
    // In a release, Flutter ignores a link that no intent filter declares.
    // Debug builds follow every link, so they do not show the mistake.
    const main = 'android/app/src/main';
    final shortcuts = File('$main/res/xml/shortcuts.xml').readAsStringSync();
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    final links = [
      for (final m in RegExp('android:data="([^"]+)"').allMatches(shortcuts))
        Uri.parse(m[1]!),
    ];
    final declared = {
      for (final m in RegExp('android:path="([^"]+)"').allMatches(manifest))
        m[1],
    };

    // What a tap on a widget opens.
    final widgets = File(
      'packages/ascend_native/android/src/main/kotlin/app/ascend/bridge/'
      'Widgets.kt',
    ).readAsStringSync();
    links
      ..addAll([
        for (final m in RegExp(r'Uri\.parse\("([^"]+)"').allMatches(widgets))
          Uri.parse(m[1]!),
      ])
      // What a tap on a reminder opens.
      ..addAll([
        for (final period in AthkarPeriod.values)
          Uri.parse('ascend://open/athkar/${period.categoryId}'),
        Uri.parse('ascend://open/zad/hifz'),
      ]);

    expect(links, hasLength(greaterThan(4)));
    expect({for (final link in links) link.path}, declared);
    for (final link in links) {
      expect(
        manifest,
        contains('android:scheme="${link.scheme}" android:host="${link.host}"'),
      );
    }
    // The filter has no DEFAULT category, so a link must name the activity.
    expect(manifest, isNot(contains('category.DEFAULT')));
    expect(widgets, contains('.setComponent('));
    expect(manifest, isNot(contains('category.BROWSABLE')));
  });
}
