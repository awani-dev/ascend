import 'package:ascend/core/format.dart';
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
  String name(PrayerSubject subject) =>
      subject.isJumuah ? l10n.jumuah : format.prayer(subject.prayer);
  String at(PrayerSubject subject) {
    final time = format.time(subject.prayerAt, zone);
    return !subject.isAtMosque
        ? time
        : subject.isJumuah
        ? l10n.sermonAt(time)
        : l10n.iqamaAt(time);
  }

  return switch (subject) {
    PrayerSubject(trigger: BeforePrayer(:final offset)) => (
      l10n.beforeTime(format.timeLeft(offset.value), name(subject)),
      at(subject),
    ),
    PrayerSubject(trigger: BeforeIqama(:final offset)) => (
      l10n.beforeIqamaOf(format.timeLeft(offset.value), name(subject)),
      at(subject),
    ),
    PrayerSubject(trigger: AtPrayer()) => (
      l10n.prayerNow(name(subject)),
      at(subject),
    ),
    PrayerSubject(trigger: AfterPrayer(:final offset)) => (
      l10n.afterTime(format.timeLeft(offset.value), name(subject)),
      at(subject),
    ),
    ExtraTimeSubject(:final time, :final trigger, :final timeAt) => (
      switch (trigger) {
        // These have no iqama.
        BeforePrayer(:final offset) || BeforeIqama(:final offset) =>
          l10n.beforeTime(format.timeLeft(offset.value), format.extra(time)),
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
  };
}
