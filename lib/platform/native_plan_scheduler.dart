import 'package:ascend/core/format.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/moon/domain/moon.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/replanner.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:ascend/platform/native_style.dart';
import 'package:ascend/platform/native_vibration.dart';
import 'package:ascend/platform/reminder_texts.dart';
import 'package:ascend_native/ascend_native.dart';
import 'package:flutter/widgets.dart' show Locale;

/// Translates a domain plan into localized native messages.
final class NativePlanScheduler implements PlanScheduler {
  const new({
    required this._host,
    required this._zones,
    required this._customSoundPath,
  });

  final AscendHostApi _host;
  final ZoneService _zones;
  final String Function(String soundId) _customSoundPath;

  @override
  Future<void> apply(SchedulePlan plan, AppSettings settings) async =>
      await _host.applyPlan(
        toNative(plan, settings, phoneUses24Hours: await _host.uses24Hours()),
      );

  @override
  Future<void> showNow(
    PlannedReminder reminder,
    HijriDate? today,
    AppSettings settings,
  ) async {
    final plan = SchedulePlan(
      reminders: [reminder],
      alarms: const [],
      timeline: const [],
      hijriChanges: [if (today != null) (from: reminder.at, date: today)],
      silences: const [],
    );
    final uses24Hours = await _host.uses24Hours();
    await _host.showReminder(
      toNative(plan, settings, phoneUses24Hours: uses24Hours).reminders.single,
    );
  }

  @override
  Future<void> startAlarmTest(DateTime at, AppSettings settings) async =>
      await _host.startAlarmTest(
        testAlarm(at, settings, phoneUses24Hours: await _host.uses24Hours()),
      );

  @override
  Future<void> cancelAlarmTest() => _host.cancelAlarmTest();

  /// Goes through [toNative], so it cannot differ from a planned alarm.
  NativeAlarm testAlarm(
    DateTime at,
    AppSettings settings, {
    required bool phoneUses24Hours,
  }) {
    final defaults = settings.alarmDefaults;
    final clock = _zones.wallClock(at, settings.place?.zoneId ?? 'UTC');
    final alarm = Alarm(
      id: AlarmId.test,
      anchor: ClockAnchor(.of(clock)),
      label: lookupAppLocalizations(Locale(settings.display.language.code))
          .testAlarm,
      soundId: defaults.soundId,
      snooze: defaults.snooze,
      challenge: defaults.challenge,
    );
    final plan = SchedulePlan(
      reminders: const [],
      alarms: [(alarm: alarm, at: at)],
      timeline: const [],
      hijriChanges: const [],
      silences: const [],
    );
    final native = toNative(
      plan,
      settings,
      phoneUses24Hours: phoneUses24Hours,
    ).alarms.single;
    // Without a city, the app does not know which clock the phone shows.
    return settings.place == null ? (native..body = '') : native;
  }

  NativePlan toNative(
    SchedulePlan plan,
    AppSettings settings, {
    required bool phoneUses24Hours,
  }) {
    final language = settings.display.language;
    final l10n = lookupAppLocalizations(Locale(language.code));
    final format = Formatter(
      l10n,
      settings.display,
      _zones,
      phoneUses24Hours: phoneUses24Hours,
      hasJumuah: settings.notifications.hasJumuah,
    );
    final zone = settings.place?.zoneId ?? 'UTC';
    final look = settings.notifications.look;
    return NativePlan(
      reminders: [
        for (final reminder in plan.reminders)
          _reminder(reminder, format, zone, settings, [
            if (look.showHijri)
              if (plan.hijriChanges
                      .where((c) => !c.from.isAfter(reminder.at))
                      .lastOrNull
                  case final change?)
                format.hijri(change.date),
            if (look.showPlace) ?settings.place?.nameFor(language.code),
          ]),
      ],
      alarms: [
        for (final (:alarm, :at) in plan.alarms)
          _alarm(alarm, at, settings, format, zone),
      ],
      timeline: [
        for (final item in plan.timeline)
          NativeTimelineEntry(
            prayerId: item.prayer.name,
            name: format.prayer(item.prayer, weekday: item.day.weekday),
            timeText: format.time(item.at, zone),
            atMs: item.at.millisecondsSinceEpoch,
            day: '${item.day}',
            moonCycle: Moon.lightAt(item.at).cycle,
          ),
      ],
      fasts: [
        for (final fast in plan.fasts)
          NativeFast(
            startMs: fast.start.millisecondsSinceEpoch,
            endMs: fast.end.millisecondsSinceEpoch,
          ),
      ],
      silences: [
        for (final window in plan.silences)
          NativeSilence(
            startMs: window.start.millisecondsSinceEpoch,
            endMs: window.end.millisecondsSinceEpoch,
          ),
      ],
      silenceAlarmsOnly:
          settings.doNotDisturb.exceptions == DoNotDisturbExceptions.alarmsOnly,
      hijri: [
        for (final change in plan.hijriChanges)
          NativeHijriLabel(
            fromMs: change.from.millisecondsSinceEpoch,
            text: format.hijri(change.date),
          ),
      ],
      strings: _strings(l10n),
      placeName: settings.place?.nameFor(language.code) ?? '',
      persistentEnabled:
          settings.notifications.persistent.enabled && settings.place != null,
      persistentExpanded: settings.notifications.persistent.expanded,
      persistentOnLockScreen:
          settings.notifications.persistent.showOnLockScreen,
      rightToLeft: language.isRightToLeft,
      style: nativeStyle(settings),
    );
  }

  NativeAlarm _alarm(
    Alarm alarm,
    DateTime at,
    AppSettings settings,
    Formatter format,
    String zone,
  ) {
    final rule = format.alarmRuleOn(alarm, _zones.dateAt(at, zone).weekday);
    return NativeAlarm(
      id: '${alarm.id.value}|${at.millisecondsSinceEpoch}',
      atMs: at.millisecondsSinceEpoch,
      title: alarm.label.isEmpty ? rule : alarm.label,
      body: alarm.label.isEmpty ? format.time(at, zone) : rule,
      label: alarm.label,
      moment: _moment(alarm, at, format, zone),
      soundId: alarm.soundId,
      customSoundPath: _customPath(settings, alarm.soundId),
      vibrate: alarm.vibrate,
      rampSeconds: settings.alarmDefaults.rampSeconds,
      volume: settings.alarmDefaults.volume,
      snoozeMinutes: alarm.snooze.value,
      maxSnoozes: alarm.maxSnoozes,
      challenge: switch (alarm.challenge) {
        DismissChallenge.none => NativeChallenge.none,
        DismissChallenge.shake => NativeChallenge.shake,
        DismissChallenge.math => NativeChallenge.math,
      },
    );
  }

  /// Where the user's own sound [id] lies, or null for one of the app's.
  String? _customPath(AppSettings settings, String id) =>
      settings.customSounds.containsKey(id) ? _customSoundPath(id) : null;

  /// What the phone shows without the app.
  static NativeStrings _strings(AppLocalizations l10n) => NativeStrings(
    next: l10n.nextLabel,
    snooze: l10n.snooze,
    dismiss: l10n.dismiss,
    stop: l10n.stop,
    shake: l10n.shakeToDismiss,
    solve: l10n.solveToDismiss,
    wrongAnswer: l10n.wrongAnswer,
    missedAlarm: l10n.missedAlarm,
    chooseCity: l10n.chooseCity,
    needsUpdate: l10n.timesNeedUpdate,
    tapToOpen: l10n.tapToOpen,
    iftar: l10n.iftar,
    channelReminders: l10n.channelReminders,
    channelSilent: l10n.channelSilent,
    channelAdhan: l10n.channelAdhan,
    channelAlarms: l10n.navAlarms,
    channelPersistent: l10n.persistentNotification,
  );

  /// The time [alarm] is measured from when it rings [at].
  NativeMoment? _moment(
    Alarm alarm,
    DateTime at,
    Formatter format,
    String zone,
  ) {
    if (alarm.anchor is ClockAnchor) return null;
    final weekday = _zones.dateAt(at, zone).weekday;
    final time = alarm.timeOn(weekday);
    final moment = at.subtract(Duration(minutes: time));
    final name = format.anchor(alarm.anchor, weekday: weekday);
    final clock = format.time(moment, zone);
    final text = '$name \u00B7 $clock';
    return NativeMoment(
      atMs: moment.millisecondsSinceEpoch,
      text: text,
      untilText: alarm.anchor is PrayerAnchor
          ? '${format.l10n.untilNext(name)} \u00B7 $clock'
          : text,
    );
  }

  NativeReminder _reminder(
    PlannedReminder reminder,
    Formatter format,
    String zone,
    AppSettings settings,
    List<String> details,
  ) {
    final (title, body) = reminderTexts(reminder.subject, format, zone);
    return NativeReminder(
      id: reminder.id,
      atMs: reminder.at.millisecondsSinceEpoch,
      title: title,
      body: [body, ...details].join(' · '),
      delivery: switch (reminder.delivery) {
        ReminderDelivery.silent => NativeDelivery.silent,
        ReminderDelivery.vibrate => NativeDelivery.vibrate,
        ReminderDelivery.standard => NativeDelivery.standard,
        ReminderDelivery.adhan => NativeDelivery.adhan,
      },
      vibration: reminder.vibration.native,
      soundId: reminder.soundId,
      volume: settings.notifications.adhanVolume,
      customSoundPath: _customPath(settings, reminder.soundId),
      page: switch (reminder.subject) {
        AthkarSubject(:final period) => '/athkar/${period.categoryId}',
        HifzSubject() => '/zad/hifz',
        _ => null,
      },
      targetMs: switch (reminder.subject) {
        PrayerSubject(trigger: BeforePrayer(), prayerAt: final at) ||
        FastingSubject(offset: Minutes(), prayerAt: final at) ||
        ExtraTimeSubject(
          trigger: BeforePrayer(),
          timeAt: final at,
        ) => at.millisecondsSinceEpoch,
        _ => null,
      },
    );
  }
}
