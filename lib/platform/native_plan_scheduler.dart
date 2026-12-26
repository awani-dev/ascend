import 'package:ascend/core/format.dart';
import 'package:ascend/core/theme.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/domain/athkar.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/moon/domain/moon.dart';
import 'package:ascend/features/notifications/domain/do_not_disturb.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/planned_reminder.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/domain/replanner.dart';
import 'package:ascend/features/notifications/domain/schedule_plan.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/day_accent.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:ascend/platform/native_vibration.dart';
import 'package:ascend/platform/surface_palette.dart';
import 'package:ascend_native/ascend_native.dart';
import 'package:flutter/widgets.dart' show Brightness, Locale;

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
      anchor: ClockAnchor(MinuteOfDay(clock.hour * 60 + clock.minute)),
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
    );
    final zone = settings.place?.zoneId ?? 'UTC';
    final look = settings.notifications.look;
    String? customPath(String id) =>
        settings.customSounds.containsKey(id) ? _customSoundPath(id) : null;

    String rule(Alarm alarm, DateTime at) =>
        format.alarmRuleOn(alarm, _zones.dateAt(at, zone).weekday);

    return NativePlan(
      reminders: [
        for (final reminder in plan.reminders)
          _reminder(
            reminder,
            format,
            zone,
            customPath,
            settings.notifications.adhanVolume,
            [
              if (look.showHijri)
                if (plan.hijriChanges
                        .where((c) => !c.from.isAfter(reminder.at))
                        .lastOrNull
                    case final change?)
                  format.hijri(change.date),
              if (look.showPlace) ?settings.place?.nameFor(language.code),
            ],
          ),
      ],
      alarms: [
        for (final (:alarm, :at) in plan.alarms)
          NativeAlarm(
            id: '${alarm.id.value}|${at.millisecondsSinceEpoch}',
            atMs: at.millisecondsSinceEpoch,
            title: alarm.label.isEmpty ? rule(alarm, at) : alarm.label,
            body: alarm.label.isEmpty ? format.time(at, zone) : rule(alarm, at),
            label: alarm.label,
            moment: _moment(alarm, at, format, zone),
            soundId: alarm.soundId,
            customSoundPath: customPath(alarm.soundId),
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
          ),
      ],
      timeline: [
        for (final item in plan.timeline)
          NativeTimelineEntry(
            prayerId: item.prayer.name,
            name: format.prayer(item.prayer),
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
      strings: NativeStrings(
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
      ),
      placeName: settings.place?.nameFor(language.code) ?? '',
      persistentEnabled:
          settings.notifications.persistent.enabled && settings.place != null,
      persistentExpanded: settings.notifications.persistent.expanded,
      persistentOnLockScreen:
          settings.notifications.persistent.showOnLockScreen,
      rightToLeft: language.isRightToLeft,
      style: _style(settings),
    );
  }

  /// The time [alarm] is measured from when it rings [at].
  NativeMoment? _moment(
    Alarm alarm,
    DateTime at,
    Formatter format,
    String zone,
  ) {
    if (alarm.anchor is ClockAnchor) return null;
    final time = alarm.timeOn(_zones.dateAt(at, zone).weekday);
    final moment = at.subtract(Duration(minutes: time));
    final name = format.anchor(alarm.anchor);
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

  static NativeStyle _style(AppSettings settings) {
    final notifications = settings.notifications;
    final widget = settings.widget;
    final appearance = settings.appearance;
    NativePalette palette(AppearanceSettings look, Brightness phone) {
      final colors = SurfacePalette.of(widget.theme, look, phone: phone);
      return NativePalette(
        background: colors.background.toARGB32(),
        text: colors.text.toARGB32(),
        accent: colors.accent.toARGB32(),
        muted: colors.muted.toARGB32(),
      );
    }

    int accent(AppearanceSettings look, Brightness brightness) =>
        notificationAccent(
          notifications.color,
          brightness,
          AscendTheme.accent(look.seedColor, brightness).primary,
        ).toARGB32();
    int? color(AppearanceSettings look) => switch (notifications.color) {
      NotificationColor.amber => 0xFFB86A00,
      NotificationColor.accent => look.seedColor,
      NotificationColor.neutral => null,
    };
    const times = Prayer.values;
    return NativeStyle(
      color: color(appearance),
      dayColors: [
        if (appearance.followsDay && !appearance.dynamicColor)
          for (final (i, time) in times.indexed)
            if (appearance.at(time) case final look)
              NativeDayColors(
                untilPrayerId: times[(i + 1) % times.length].name,
                color: color(look),
                accentLight: accent(look, Brightness.light),
                accentDark: accent(look, Brightness.dark),
                widgetInLight: palette(look, Brightness.light),
                widgetInDark: palette(look, Brightness.dark),
              ),
      ],
      colorFromWallpaper:
          notifications.color == NotificationColor.accent &&
          appearance.dynamicColor,
      usesWallpaper: appearance.dynamicColor,
      showCountdown: notifications.persistent.showCountdown,
      showFasting: notifications.persistent.showFasting,
      showMoon: notifications.persistent.showMoon,
      icon: switch (notifications.icon) {
        NotificationIcon.moon => NativeNotificationIcon.moon,
        NotificationIcon.prayer => NativeNotificationIcon.prayer,
        NotificationIcon.app => NativeNotificationIcon.app,
      },
      accentLight: accent(appearance, Brightness.light),
      accentDark: accent(appearance, Brightness.dark),
      isSouthern: (settings.place?.point.latitude ?? 0) < 0,
      showHijri: notifications.persistent.showHijri,
      showPlace: notifications.persistent.showPlace,
      showSunrise: notifications.persistent.showSunrise,
      widgetTheme: switch (widget.theme) {
        HomeWidgetTheme.system => NativeWidgetTheme.system,
        HomeWidgetTheme.dark => NativeWidgetTheme.dark,
        HomeWidgetTheme.light => NativeWidgetTheme.light,
        HomeWidgetTheme.accent => NativeWidgetTheme.accent,
      },
      widgetInLight: palette(appearance, Brightness.light),
      widgetInDark: palette(appearance, Brightness.dark),
      widgetOpacity: widget.opacity,
      widgetTextSize: widget.textSize,
      widgetShowCountdown: widget.showCountdown,
      widgetShowHijri: widget.showHijri,
      widgetShowPlace: widget.showPlace,
      widgetShowPrayers: widget.showPrayers,
      reminderCountdown: notifications.look.countdown,
      reminderPopUp: notifications.look.popUp,
      reminderOnLockScreen: notifications.look.onLockScreen,
      reminderMinutes: notifications.look.minutes,
    );
  }

  NativeReminder _reminder(
    PlannedReminder reminder,
    Formatter format,
    String zone,
    String? Function(String) customPath,
    int volume,
    List<String> details,
  ) {
    final l10n = format.l10n;
    final (title, body) = switch (reminder.subject) {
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
      volume: volume,
      customSoundPath: customPath(reminder.soundId),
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
