import 'package:flutter/services.dart';

/// Opens the phone's own share sheet with [text]. It is the call behind
/// "Share" in Flutter's text selection menu, so no package is needed.
Future<void> shareText(String text) =>
    SystemChannels.platform.invokeMethod<void>('Share.invoke', text);
