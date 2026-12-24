import 'dart:async';

import 'package:ascend/core/error_log.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/share.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Takes the place of the app when its data cannot be opened. It uses nothing
/// that needs that data, so it follows the language and theme of the phone.
class StartFailedApp extends StatefulWidget {
  const new({required this.log, required this.onRetry, super.key});

  final ErrorLog log;
  final Future<void> Function() onRetry;

  @override
  State<StartFailedApp> createState() => _StartFailedAppState();
}

class _StartFailedAppState extends State<StartFailedApp> {
  bool _isTrying = false;

  Future<void> _retry() async {
    setState(() => _isTrying = true);
    await widget.onRetry();
    if (mounted) setState(() => _isTrying = false);
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: ThemeData(),
    darkTheme: ThemeData(brightness: Brightness.dark),
    home: Builder(
      builder: (context) {
        final l10n = context.l10n;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: EmptyState(
                    icon: Icons.error_outline_outlined,
                    text: '${l10n.startFailed}\n\n${l10n.startFailedHint}',
                  ),
                ),
                FilledButton(
                  onPressed: _isTrying ? null : () => unawaited(_retry()),
                  child: Text(l10n.tryAgain),
                ),
                TextButton(
                  onPressed: () => unawaited(shareText(widget.log.read())),
                  child: Text(l10n.errorLog),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    ),
  );
}
