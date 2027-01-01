import 'dart:ui';

import 'package:ascend/app.dart';
import 'package:ascend/core/error_log.dart';
import 'package:ascend/core/licenses.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/services.dart';
import 'package:ascend/core/start_failed.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  registerBundledLicenses();
  final log = await openErrorLog();
  _logUncaughtErrors(log);
  await _start(log);
}

Future<void> _start(ErrorLog log) async {
  try {
    final services = await AppServices.create(log);
    final (settings, uses24Hours) = await (
      services.settings.load(),
      services.device.uses24Hours(),
    ).wait;
    if (settings.appearance.font case final font?) {
      await services.files.loadFont(font);
    }
    if (backgroundReplanHandle() case final handle?) {
      await services.device.registerBackground(handle);
    }
    runApp(
      ProviderScope(
        overrides: [
          servicesProvider.overrideWithValue(services),
          initialSettingsProvider.overrideWithValue(settings),
          initialPhoneClockProvider.overrideWithValue(uses24Hours),
        ],
        child: const AscendApp(),
      ),
    );
  } on Object catch (error, stack) {
    log.add(error, stack);
    runApp(StartFailedApp(log: log, onRetry: () => _start(log)));
  }
}

void _logUncaughtErrors(ErrorLog log) {
  final present = FlutterError.onError;
  FlutterError.onError = (details) {
    present?.call(details);
    log.add(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    log.add(error, stack);
    return true;
  };
}
