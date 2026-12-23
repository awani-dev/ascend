import 'dart:io';

import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(int color) =>
    '#${(color & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

String _capital(String name) => name[0].toUpperCase() + name.substring(1);

/// The icons are named in Dart, the Android manifest, Swift and the Xcode
/// project. If one lags behind, an icon cannot be chosen.
void main() {
  final manifest = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();
  final aliases = {
    for (final alias in RegExp(
      '<activity-alias.*?</activity-alias>',
      dotAll: true,
    ).allMatches(manifest))
      RegExp('app.ascend.icon" android:value="([a-z]+)"')
              .firstMatch(alias[0]!)![1]!:
          alias[0]!,
  };

  test('Android has one entry in the launcher for each icon', () {
    expect(aliases.keys, AppIcon.values.map((i) => i.name));
    for (final MapEntry(key: name, value: alias) in aliases.entries) {
      final isDefault = name == AppIcon.graphite.name;
      expect(alias, contains('android:enabled="$isDefault"'));
      expect(alias, contains('category.LAUNCHER'));
      expect(alias, contains('@xml/shortcuts'));
      final icon = isDefault ? 'ic_launcher' : 'ic_launcher_$name';
      expect(alias, contains('"@mipmap/$icon"'));
      expect(
        File('android/app/src/main/res/mipmap-anydpi-v26/$icon.xml')
            .existsSync(),
        isTrue,
      );
    }
    // The activity must not be a second entry, and the name of the first
    // alias keeps its place on the home screen after an update.
    expect('category.LAUNCHER'.allMatches(manifest), hasLength(4));
    expect(aliases['graphite'], contains('android:name=".MainActivity"'));
  });

  test('iOS has every icon', () {
    final swift = File(
      'packages/ascend_native/ios/ascend_native/Sources/ascend_native/'
      'AscendNativePlugin.swift',
    ).readAsStringSync();
    final project = File('ios/Runner.xcodeproj/project.pbxproj')
        .readAsStringSync();
    for (final icon in AppIcon.values) {
      final isDefault = icon == AppIcon.graphite;
      final set = isDefault ? 'AppIcon' : 'AppIcon${_capital(icon.name)}';
      expect(
        swift,
        contains('"${icon.name}": ${isDefault ? 'nil' : '"$set"'}'),
      );
      expect(project, contains(set));
      for (final style in ['light', 'dark', 'tinted']) {
        expect(
          File('ios/Runner/Assets.xcassets/$set.appiconset/AppIcon-$style.png')
              .existsSync(),
          isTrue,
        );
      }
    }
  });

  test('the settings draw the icons in their own colours', () {
    for (final icon in AppIcon.values) {
      final master = File('design/icon/${icon.name}/master.svg')
          .readAsStringSync();
      expect(master, contains('fill="${_hex(icon.background)}"'));
      expect(master, contains('stroke="${_hex(icon.peak)}"'));
      expect(master, contains('r="86" fill="${_hex(icon.sun)}"'));
      expect(master, contains('d="M262 728L512 292L762 728"'));
    }
  });

  test('the arch chosen for notifications becomes the new symbol', () {
    final json = {...const NotificationSettings().toJson(), 'icon': 'arch'};
    expect(NotificationSettings.fromJson(json).icon, NotificationIcon.app);
  });
}
