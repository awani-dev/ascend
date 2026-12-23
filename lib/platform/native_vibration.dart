import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend_native/ascend_native.dart';

extension NativeReminderVibration on ReminderVibration {
  NativeVibration get native => switch (this) {
    ReminderVibration.off => NativeVibration.off,
    ReminderVibration.brief => NativeVibration.brief,
    ReminderVibration.normal => NativeVibration.normal,
    ReminderVibration.long => NativeVibration.long,
    ReminderVibration.pulsing => NativeVibration.pulsing,
  };
}
