import 'package:ascend/core/time.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/zad/domain/hifz_due.dart';

/// Why a planned reminder exists. Presentation turns this into words.
sealed class ReminderSubject {
  const new();
}

final class PrayerSubject extends ReminderSubject {
  const new(
    this.prayer,
    this.trigger,
    this.prayerAt, {
    this.breaksFast = false,
    this.isJumuah = false,
    this.isFixed = false,
  });
  final Prayer prayer;
  final ReminderTrigger trigger;

  /// The beginning of its time, or of the prayer in the mosque if [isFixed].
  final DateTime prayerAt;

  /// Maghrib on a day of fasting: the same reminder announces iftar.
  final bool breaksFast;
  final bool isJumuah;
  final bool isFixed;
}

/// Sunrise, Duha, midnight or the last third of the night.
final class ExtraTimeSubject extends ReminderSubject {
  const new(this.time, this.trigger, this.timeAt);
  final ExtraTime time;
  final ReminderTrigger trigger;
  final DateTime timeAt;
}

final class AthkarSubject extends ReminderSubject {
  const new(this.period);
  final AthkarPeriod period;
}

/// Before Fajr, before Maghrib, or at Maghrib when [offset] is null.
final class FastingSubject extends ReminderSubject {
  const new({
    required this.prayer,
    required this.prayerAt,
    required this.offset,
  });
  final Prayer prayer;
  final DateTime prayerAt;
  final Minutes? offset;
}

/// The verses that are due on a day.
final class HifzSubject extends ReminderSubject {
  const new(this.due);
  final HifzDue due;
}

final class PlannedReminder {
  const new({
    required this.id,
    required this.at,
    required this.subject,
    required this.delivery,
    required this.vibration,
    required this.soundId,
  });

  /// A reminder for a prayer still to come, as if it were due [now].
  factory sample({
    required Prayer prayer,
    required CivilDate day,
    required DateTime prayerAt,
    required DateTime now,
    required NotificationSettings settings,
  }) {
    final rule = settings.usualRule(day, prayer);
    final left = Minutes(prayerAt.difference(now).startedMinutes);
    return PlannedReminder(
      id: 'sample',
      at: now,
      subject: PrayerSubject(
        prayer,
        BeforePrayer(left),
        prayerAt,
        isJumuah: settings.isJumuah(prayer, day),
      ),
      delivery: settings.applied(rule.delivery),
      vibration: rule.vibration,
      soundId: rule.soundId,
    );
  }

  final String id;
  final DateTime at;
  final ReminderSubject subject;
  final ReminderDelivery delivery;
  final ReminderVibration vibration;
  final String soundId;
}
