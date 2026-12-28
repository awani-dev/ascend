import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/domain/app_icon.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// The version of the installed app, with its build.
final versionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

/// Whether the phone offers the colours of its wallpaper.
final hasWallpaperColorsProvider = FutureProvider<bool>((ref) async {
  try {
    return await DynamicColorPlugin.getCorePalette() != null;
  } on Exception {
    return false;
  }
});

/// The icon in use, which the system remembers. Null where it has no choice.
final appIconProvider = AsyncNotifierProvider<AppIconController, AppIcon?>(
  AppIconController.new,
);

class AppIconController extends AsyncNotifier<AppIcon?> {
  @override
  Future<AppIcon?> build() => ref.watch(servicesProvider).device.appIcon();

  Future<void> choose(AppIcon icon) async {
    final device = ref.read(servicesProvider).device;
    try {
      await device.setAppIcon(icon);
    } on PlatformException {
      // The picker goes on showing the icon the system kept.
    }
    state = AsyncData(await device.appIcon());
  }
}
