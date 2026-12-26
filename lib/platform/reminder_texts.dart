import 'package:ascend/core/format.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';

/// The title and the text of the notification about [subject].
(String title, String body) reminderTexts(
  ReminderSubject subject,
  Formatter format,
  String zone,
) {
  final l10n = format.l10n;
  return switch (subject) {
    PrayerSubject(
      :final prayer,
      trigger: BeforePrayer(:final offset),
      :final prayerAt,
    ) =>
      (
        l10n.beforeTime(format.timeLeft(offset.value), format.prayer(prayer)),
        format.time(prayerAt, zone),
      ),
    PrayerSubject(
      :final prayer,
      trigger: AtPrayer(),
      :final prayerAt,
      :final breaksFast,
    ) =>
      (
        l10n.prayerNow(format.prayer(prayer)),
        [
          if (breaksFast) l10n.breakFast,
          format.time(prayerAt, zone),
        ].join(' · '),
      ),
    FastingSubject(:final prayer, :final prayerAt, :final offset) => (
      switch (offset) {
        null => l10n.breakFast,
        final m when prayer == Prayer.fajr => l10n.suhoorEndsIn(
          format.timeLeft(m.value),
        ),
        final m => l10n.iftarIn(format.timeLeft(m.value)),
      },
      '${format.prayer(prayer)} · ${format.time(prayerAt, zone)}',
    ),
    PrayerSubject(
      :final prayer,
      trigger: AfterPrayer(:final offset),
      :final prayerAt,
    ) =>
      (
        l10n.afterTime(format.timeLeft(offset.value), format.prayer(prayer)),
        format.time(prayerAt, zone),
      ),
    ExtraTimeSubject(:final time, :final trigger, :final timeAt) => (
      switch (trigger) {
        BeforePrayer(:final offset) => l10n.beforeTime(
          format.timeLeft(offset.value),
          format.extra(time),
        ),
        AtPrayer() => format.extra(time),
        AfterPrayer(:final offset) => l10n.afterTime(
          format.timeLeft(offset.value),
          format.extra(time),
        ),
      },
      [
        if (trigger is AtPrayer && time == ExtraTime.sunrise) l10n.fajrEnded,
        format.time(timeAt, zone),
      ].join(' · '),
    ),
    AthkarSubject(period: AthkarPeriod.morning) => (
      l10n.morningAthkar,
      l10n.athkarReminderBody,
    ),
    AthkarSubject(period: AthkarPeriod.evening) => (
      l10n.eveningAthkar,
      l10n.athkarReminderBody,
    ),
    HifzSubject(:final due) => (
      switch (format.places(due)) {
        final place? when due.isReview => l10n.dueForReview(place),
        final place? => l10n.readyToLearn(place),
        null when due.isReview => format.digits(l10n.reviewVerses(due.count)),
        null => format.digits(l10n.learnVerses(due.count)),
      },
      format.aboutMinutes(due.time),
    ),
  };
}
