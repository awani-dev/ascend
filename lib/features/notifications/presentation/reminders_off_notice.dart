import 'package:ascend/core/providers.dart';
import 'package:ascend/features/settings/presentation/settings_column.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

extension RemindersSwitch on WidgetRef {
  /// Turns on the switch that every reminder depends on.
  void turnOnReminders() => change(
    (s) => s.copyWith(notifications: s.notifications.copyWith(enabled: true)),
  );
}

/// For pages with reminders of their own: says that the main switch keeps them
/// back, and turns it on. Nothing while it is on.
class RemindersOffNotice extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(settingsProvider.select((s) => s.notifications.enabled))) {
      return const SizedBox.shrink();
    }
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.secondaryContainer,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.remindersOff,
              style: TextStyle(color: colors.onSecondaryContainer),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: ref.turnOnReminders,
                child: Text(context.l10n.turnOn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
