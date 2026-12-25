import 'dart:io';

import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/zad/domain/challenge.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the manifest declares the page of every shortcut and widget', () {
    // In a release, Flutter ignores a link that no intent filter declares.
    // Debug builds follow every link, so they do not show the mistake.
    const main = 'android/app/src/main';
    final shortcuts = File('$main/res/xml/shortcuts.xml').readAsStringSync();
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();
    // Without the filter for shared challenges, which the next test is about.
    final open = [
      for (final filter in RegExp(
        '<intent-filter>.*?</intent-filter>',
        dotAll: true,
      ).allMatches(manifest))
        if (!filter[0]!.contains('/zad/challenge/')) filter[0]!,
    ].join();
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
    // These filters have no DEFAULT category, so a link must name the activity.
    expect(open, isNot(contains('category.DEFAULT')));
    expect(widgets, contains('.setComponent('));
    expect(open, isNot(contains('category.BROWSABLE')));
  });

  test('only a shared challenge can be opened from outside', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final open = [
      for (final m in RegExp(
        '<intent-filter>.*?</intent-filter>',
        dotAll: true,
      ).allMatches(manifest))
        if (m[0]!.contains('category.BROWSABLE')) m[0]!,
    ];

    expect(open, hasLength(1));
    expect(
      [
        for (final m in RegExp('<data ([^/]*(/[^>]+)*)/>').allMatches(open[0]))
          m[1]!.trim(),
      ],
      [
        'android:scheme="ascend" android:host="open"',
        'android:pathPrefix="/zad/challenge/"',
      ],
    );
    for (final challenge in Challenge.values) {
      expect(
        Uri.parse(challenge.link).path,
        '/zad/challenge/${challenge.name}',
      );
    }
  });
}
