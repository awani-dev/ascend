import 'dart:async';

import 'package:ascend/core/arabic.dart';
import 'package:ascend/core/badges.dart';
import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/search_field.dart';
import 'package:ascend/features/fasting/presentation/fasting_providers.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/onboarding_permissions/presentation/alarm_problem.dart';
import 'package:ascend/features/onboarding_permissions/presentation/device_status.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/presentation/settings_providers.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
import 'package:ascend/features/settings/presentation/sound_tile.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// One searchable destination in settings. Entries of one group share a card.
typedef _Entry = ({
  int group,
  Widget icon,
  String title,
  List<String> contents,
  String path,
});

List<_Entry> _entries(
  AppLocalizations l, {
  required bool isAndroid,
  required bool offersAdhan,
}) => [
  (
    group: 0,
    icon: const Icon(Icons.place_outlined),
    title: l.location,
    contents: [l.useGps, l.searchCity, l.coordinates, l.timeZone],
    path: '/location',
  ),
  (
    group: 0,
    icon: const Icon(Icons.calculate_outlined),
    title: l.calculation,
    contents: [
      l.method,
      l.madhab,
      l.highLatitude,
      l.adjustments,
      l.jumuah,
      l.sermonFixed,
      l.iqama,
      l.dhuhrFixed,
    ],
    path: SettingsSection.calculation.path,
  ),
  (
    group: 1,
    icon: const Icon(Icons.translate_outlined),
    title: l.display,
    contents: [
      l.language,
      l.clockFormat,
      l.use12Hour,
      l.use24Hour,
      l.arabicDigits,
      l.firstWeekday,
      l.otherTimes,
      l.sunriseAndDuha,
      l.duha,
      l.midnight,
      l.lastThird,
    ],
    path: SettingsSection.display.path,
  ),
  (
    group: 1,
    icon: const Icon(Icons.palette_outlined),
    title: l.appearance,
    contents: [
      l.theme,
      l.pureBlack,
      l.dynamicColor,
      l.accentColor,
      l.interfaceFont,
      l.arabicFont,
      l.textSize,
      l.belowArabic,
      l.sizeBelowArabic,
      l.translation,
      l.transliteration,
      l.reward,
      l.progressThickness,
      l.animationSpeed,
      l.resetPage,
    ],
    path: SettingsSection.appearance.path,
  ),
  (
    group: 2,
    icon: const Icon(Icons.notifications_outlined),
    title: l.notifications,
    contents: [
      l.reminders,
      l.quietHours,
      if (offersAdhan) l.silenceAdhan,
      l.persistentNotification,
      l.reminderLook,
      l.sound,
      if (isAndroid) ...[
        l.deliveryVibrate,
        l.vibration,
        l.notificationIcon,
        if (offersAdhan) l.adhanVolume,
      ],
    ],
    path: SettingsSection.notifications.path,
  ),
  (
    group: 2,
    icon: const Icon(Icons.alarm_outlined),
    title: l.navAlarms,
    contents: [
      l.sound,
      l.snoozeLength,
      l.challenge,
      if (isAndroid) ...[l.alarmVolume, l.volumeRamp],
      l.testAlarm,
    ],
    path: SettingsSection.alarms.path,
  ),
  if (isAndroid)
    (
      group: 2,
      icon: const Icon(Icons.do_not_disturb_on_outlined),
      title: l.dnd,
      contents: [
        l.dndSwitch,
        l.dndPrayers,
        l.jumuah,
        l.dndTarawih,
        l.dndAllows,
      ],
      path: SettingsSection.doNotDisturb.path,
    ),
  // iOS draws its widgets in its own style.
  if (isAndroid)
    (
      group: 2,
      icon: const Icon(Icons.widgets_outlined),
      title: l.homeWidget,
      contents: [l.background, l.opacity, l.textSize, l.addWidget],
      path: SettingsSection.widget.path,
    ),
  (
    group: 3,
    icon: const Icon(Icons.dark_mode_outlined),
    title: l.fasting,
    contents: [l.suhoorReminder, l.iftarReminder, l.fastingDays, l.askOnHome],
    path: SettingsSection.fasting.path,
  ),
  (
    group: 3,
    icon: const DrawnIcon(Glyph.hands),
    title: l.navAthkar,
    contents: [
      l.morningEnds,
      l.eveningStarts,
      l.textSize,
      l.arabicFont,
      l.belowArabic,
      l.sizeBelowArabic,
      l.translation,
      l.transliteration,
      l.reward,
      l.haptics,
      l.hapticStrength,
      l.hapticMilestones,
      l.dailyReset,
      l.resetPage,
    ],
    path: SettingsSection.athkar.path,
  ),
  (
    group: 3,
    icon: const DrawnIcon(Glyph.book),
    title: l.navQuran,
    contents: [
      l.textSize,
      l.font,
      l.readingLayout,
      l.belowArabic,
      l.sizeBelowArabic,
      l.translation,
      l.pageColor,
      l.showZad,
      l.dailyGoal,
      l.dhikrThird,
      l.timePerDay,
      l.keepAwake,
      l.resumeReading,
      l.resetPage,
    ],
    path: SettingsSection.quran.path,
  ),
  (
    group: 1,
    icon: const Icon(Icons.calendar_month_outlined),
    title: l.hijriCalendar,
    contents: [l.calendarSystem, l.dayAdjustment],
    path: SettingsSection.hijri.path,
  ),
  (
    group: 2,
    icon: const Icon(Icons.health_and_safety_outlined),
    title: l.reliability,
    contents: [l.permissions, l.battery, l.rescheduleNow, l.diagnostics],
    path: '/reliability',
  ),
  (
    group: 4,
    icon: const Icon(Icons.import_export_outlined),
    title: l.data,
    contents: [l.exportSettings, l.importSettings, l.resetSettings],
    path: SettingsSection.data.path,
  ),
  if (isAndroid)
    (
      group: 4,
      icon: const Icon(Icons.volunteer_activism_outlined),
      title: l.support,
      contents: [l.supportHint],
      path: SettingsSection.support.path,
    ),
  (
    group: 4,
    icon: const Icon(Icons.info_outlined),
    title: l.about,
    contents: [l.version, l.privacyPolicy, l.licenses, l.credits],
    path: SettingsSection.about.path,
  ),
];

class SettingsScreen extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Appearance needs these at once: a page opens as a still picture, and
    // what comes later pushes the rest down when it ends.
    ref
      ..read(appIconProvider)
      ..read(hasWallpaperColorsProvider);
  }

  /// What is chosen now on each page, by its path. A page of actions has none.
  Map<String, String> _values(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider);
    final isAndroid = ref.watch(servicesProvider).device.isAndroid;
    final status = ref.watch(deviceStatusProvider).value;
    final version = ref.watch(versionProvider).value;
    String onOff({required bool isOn}) => isOn ? l10n.on : l10n.off;
    return {
      '/location': ?settings.place?.nameFor(settings.display.language.code),
      SettingsSection.calculation.path: format.method(
        settings.calculation.method,
      ),
      SettingsSection.display.path: settings.display.language.nativeName,
      SettingsSection.appearance.path: switch (settings.appearance.themeMode) {
        AppThemeMode.system => l10n.themeSystem,
        AppThemeMode.light => l10n.themeLight,
        AppThemeMode.dark => l10n.themeDark,
      },
      SettingsSection.hijri.path: switch (settings.hijri.system) {
        HijriSystem.ummAlQura => l10n.ummAlQura,
        HijriSystem.tabular => l10n.tabular,
      },
      SettingsSection.notifications.path: onOff(
        isOn: settings.notifications.enabled,
      ),
      SettingsSection.alarms.path: [
        l10n.sound,
        soundName(
          context,
          settings.customSounds,
          settings.alarmDefaults.soundId,
        ),
      ].join(' · '),
      SettingsSection.doNotDisturb.path: onOff(
        isOn: settings.doNotDisturb.enabled,
      ),
      SettingsSection.widget.path: switch (settings.widget.theme) {
        HomeWidgetTheme.system => l10n.themeSystem,
        HomeWidgetTheme.dark => l10n.themeDark,
        HomeWidgetTheme.light => l10n.themeLight,
        HomeWidgetTheme.accent => l10n.accentColor,
      },
      '/reliability': ?(status == null
          ? null
          : alarmProblem(l10n, status, isAndroid: isAndroid)?.title ??
                l10n.noAlarmProblems),
      SettingsSection.fasting.path: format.nextFast(
        ref.watch(nextFastProvider),
        ref.watch(todayProvider),
      ),
      SettingsSection.athkar.path: [
        l10n.reminders,
        onOff(
          isOn:
              settings.athkar.morningReminder != null ||
              settings.athkar.eveningReminder != null,
        ),
      ].join(' · '),
      SettingsSection.quran.path:
          settings.zad.isShown && settings.quran.dailyGoal > 0
          ? format.digits(l10n.readVerses(settings.quran.dailyGoal))
          : [
              l10n.textSize,
              format.digits(settings.quran.fontSize.round()),
            ].join(' · '),
      SettingsSection.about.path: ?(version == null
          ? null
          : '${l10n.version} $version'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final query = foldArabic(_query);
    final entries = [
      for (final entry in _entries(
        l10n,
        isAndroid: ref.watch(servicesProvider).device.isAndroid,
        offersAdhan: ref.watch(settingsProvider.select((s) => s.offersAdhan)),
      ))
        if (query.isEmpty ||
            [
              entry.title,
              ...entry.contents,
            ].any((text) => foldArabic(text).contains(query)))
          entry,
    ];
    final values = _values(context);
    return ScrollPage(
      title: l10n.navSettings,
      slivers: [
        pageList(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SearchField(
                hint: l10n.searchSettings,
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            for (var group = 0; group < 5; group++)
              if (entries.where((e) => e.group == group).toList()
                  case final items when items.isNotEmpty)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final entry in items)
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: IconBadge.art(entry.icon),
                          title: Text(entry.title),
                          subtitle: Text(
                            // While searching, show which option matched.
                            query.isEmpty
                                ? values[entry.path] ??
                                      entry.contents.take(2).join(' · ')
                                : entry.contents
                                      .where(
                                        (c) => foldArabic(c).contains(query),
                                      )
                                      .join(' · '),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => unawaited(context.push(entry.path)),
                        ),
                    ],
                  ),
                ),
            if (entries.isEmpty) const EmptyState.search(),
          ],
        ),
      ],
    );
  }
}
