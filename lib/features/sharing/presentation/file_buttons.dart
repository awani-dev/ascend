import 'dart:async';
import 'dart:typed_data';

import 'package:ascend/core/messages.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

typedef NewFile = ({String name, String type, Uint8List bytes});

/// Makes a file, then shares or saves it. For the foot of a sheet, which
/// closes once the file is saved.
class FileButtons extends ConsumerStatefulWidget {
  const new({required this.make, super.key});
  final Future<NewFile> Function() make;

  @override
  ConsumerState<FileButtons> createState() => _FileButtonsState();
}

class _FileButtonsState extends ConsumerState<FileButtons> {
  bool _isBusy = false;

  Future<void> _run({required bool save}) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final services = ref.read(servicesProvider);
    final route = ModalRoute.of(context);
    setState(() => _isBusy = true);
    try {
      final (:name, :type, :bytes) = await widget.make();
      if (!save) {
        await services.device.shareFile(name, type, bytes);
      } else if (await services.files.save(name, type, bytes)) {
        route?.closeIfOpen();
        messenger.say(l10n.saved);
      }
    } on Exception catch (error, stack) {
      services.log.add(error, stack);
      // The message would be hidden behind the sheet.
      route?.closeIfOpen();
      messenger.say(l10n.fileFailed);
    }
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      FilledButton.icon(
        style: FilledButton.styleFrom(minimumSize: ButtonSize.main),
        onPressed: _isBusy ? null : () => unawaited(_run(save: false)),
        icon: const Icon(Icons.share_outlined),
        label: Text(context.l10n.share),
      ),
      OutlinedButton.icon(
        style: OutlinedButton.styleFrom(minimumSize: ButtonSize.main),
        onPressed: _isBusy ? null : () => unawaited(_run(save: true)),
        icon: const Icon(Icons.save_alt_outlined),
        label: Text(context.l10n.save),
      ),
    ];
    return context.hasLargeText
        ? Column(
            crossAxisAlignment: .stretch,
            spacing: Space.md,
            children: buttons,
          )
        : Row(
            spacing: Space.md,
            children: [for (final button in buttons) Expanded(child: button)],
          );
  }
}
