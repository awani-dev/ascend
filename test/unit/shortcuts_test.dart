import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the manifest declares the page of every launcher shortcut', () {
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

    expect(links, isNotEmpty);
    expect({for (final link in links) link.path}, declared);
    for (final link in links) {
      expect(
        manifest,
        contains('android:scheme="${link.scheme}" android:host="${link.host}"'),
      );
    }
    expect(manifest, isNot(contains('category.BROWSABLE')));
  });
}
