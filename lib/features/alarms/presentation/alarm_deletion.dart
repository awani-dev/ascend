import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:material_ui/material_ui.dart';

/// Deletes [alarm] and offers to bring it back, in its old place.
void deleteAlarm(
  BuildContext context,
  AlarmsController controller,
  PrayerAlarm alarm,
) {
  final l10n = context.l10n;
  unawaited(controller.delete(alarm.id));
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.alarmDeleted),
        persist: false,
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => unawaited(controller.save(alarm)),
        ),
      ),
    );
}
