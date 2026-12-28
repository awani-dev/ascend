import 'dart:io';

import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminder_look.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';

String _hex(int color) =>
    '#${(color & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

/// The icons are named and drawn in Dart, the Android project and the Xcode
/// project. If one lags behind, an icon cannot be chosen.
void main() {
  final names = [for (final icon in AppIcon.values) icon.name];
  const res = 'android/app/src/main/res';

  test('every shape comes in every colour, and the dome is the default', () {
    expect(names, hasLength(24));
    expect(names.toSet(), hasLength(24));
    expect(names.first, 'dome_black');
    expect(names.map(AppIcon.named), AppIcon.values);
    expect(AppIcon.named('graphite'), isNull);
    expect(AppIcon.named(null), isNull);
  });

  test('Android has one entry in the launcher for each icon', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final aliases = {
      for (final alias in RegExp(
        '<activity-alias.*?</activity-alias>',
        dotAll: true,
      ).allMatches(manifest))
        RegExp('app.ascend.icon" android:value="([a-z_]+)"')
                .firstMatch(alias[0]!)![1]!:
            alias[0]!,
    };
    expect(aliases.keys, names);
    for (final MapEntry(key: name, value: alias) in aliases.entries) {
      expect(alias, contains('android:enabled="${name == names.first}"'));
      expect(alias, contains('category.LAUNCHER'));
      expect(alias, contains('@xml/shortcuts'));
      expect(alias, contains('"@mipmap/ic_launcher_$name"'));
      for (final file in [
        'mipmap-anydpi-v26/ic_launcher_$name.xml',
        'mipmap-xxhdpi/ic_launcher_$name.png',
        'drawable/ic_launcher_${name}_foreground.xml',
      ]) {
        expect(File('$res/$file').existsSync(), isTrue, reason: file);
      }
    }
    // The activity must not be one more entry, and the name of the first
    // alias keeps its place on the home screen after an update.
    expect('category.LAUNCHER'.allMatches(manifest), hasLength(24));
    expect(aliases[names.first], contains('android:name=".MainActivity"'));
  });

  test('iOS has every icon', () {
    final plugin = File(
      'packages/ascend_native/ios/ascend_native/Sources/ascend_native/'
      'AscendNativePlugin.swift',
    ).readAsStringSync();
    expect(plugin, contains('defaultIcon = "${names.first}"'));
    final alternates = RegExp('ALTERNATE_APPICON_NAMES = "(.*?)"').allMatches(
      File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync(),
    );
    expect(alternates, hasLength(3));
    for (final list in alternates) {
      expect(list[1]!.split(' '), unorderedEquals(names.skip(1)));
    }
    for (final name in names) {
      final set = name == names.first ? 'AppIcon' : name;
      for (final file in [
        'Contents.json',
        for (final style in ['light', 'dark', 'tinted']) 'AppIcon-$style.png',
      ]) {
        expect(
          File('ios/Runner/Assets.xcassets/$set.appiconset/$file').existsSync(),
          isTrue,
          reason: '$set/$file',
        );
      }
    }
  });

  test('the settings draw the icons as the files do', () {
    for (final AppIcon(:name, :shape, :color) in AppIcon.values) {
      final master = File('design/icon/$name.svg').readAsStringSync();
      expect(
        master,
        contains('height="1024" fill="${_hex(color.background)}"'),
      );
      for (final part in shape.parts) {
        final paint = _hex(part.isAccent ? color.accent : color.main);
        final width = part.width?.round();
        expect(
          master,
          contains(
            width == null
                ? 'fill="$paint" fill-rule="evenodd" d="${part.path}"'
                : 'stroke="$paint" stroke-width="$width" '
                      'stroke-linecap="round" stroke-linejoin="round" '
                      'd="${part.path}"',
          ),
        );
      }
    }
  });

  test('the arch chosen for notifications becomes the new symbol', () {
    final json = {...const NotificationSettings().toJson(), 'icon': 'arch'};
    expect(NotificationSettings.fromJson(json).icon, NotificationIcon.app);
  });
}
