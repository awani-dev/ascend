import 'package:ascend/app.dart';
import 'package:ascend/core/licenses.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/services.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  registerBundledLicenses();
  final services = await AppServices.create();
  final settings = await services.settings.load();
  if (backgroundReplanHandle() case final handle?) {
    await services.device.registerBackground(handle);
  }
  runApp(
    ProviderScope(
      overrides: [
        servicesProvider.overrideWithValue(services),
        initialSettingsProvider.overrideWithValue(settings),
      ],
      child: const AscendApp(),
    ),
  );
}
