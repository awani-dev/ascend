import 'package:ascend/core/messages.dart';
import 'package:ascend/core/providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Leaves for the browser with [link], which stands without `https://`. The app
/// itself never goes online. False, after a message, if nothing can open it.
Future<bool> openLink(BuildContext context, WidgetRef ref, String link) async {
  final messenger = ScaffoldMessenger.of(context);
  final noBrowser = context.l10n.noBrowser;
  try {
    await ref.read(servicesProvider).device.openLink(link);
    return true;
  } on PlatformException {
    messenger.say(noBrowser);
    return false;
  }
}
