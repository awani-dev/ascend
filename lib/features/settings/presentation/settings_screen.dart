import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/page_layout.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/search_field.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:ascend/features/quran/domain/quran.dart' show foldArabic;
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/presentation/settings_sections.dart';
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
    contents: [l.method, l.madhab, l.highLatitude, l.adjustments, l.iqama],
    path: '/section/${SettingsSection.calculation.name}',
  ),
  (
    group: 1,
    icon: const Icon(Icons.translate_outlined),
    title: l.display,
    contents: [l.language, l.use24Hour, l.arabicDigits, l.firstWeekday],
    path: '/section/${SettingsSection.display.name}',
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
      l.progressThickness,
      l.animationSpeed,
    ],
    path: '/section/${SettingsSection.appearance.name}',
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
    path: '/section/${SettingsSection.notifications.name}',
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
    path: '/section/${SettingsSection.alarms.name}',
  ),
  if (isAndroid)
    (
      group: 2,
      icon: const Icon(Icons.do_not_disturb_on_outlined),
      title: l.dnd,
      contents: [l.dndSwitch, l.dndPrayers, l.dndTimes, l.dndAllows],
      path: '/section/${SettingsSection.doNotDisturb.name}',
    ),
  // iOS draws its widgets in its own style.
  if (isAndroid)
    (
      group: 2,
      icon: const Icon(Icons.widgets_outlined),
      title: l.homeWidget,
      contents: [l.background, l.opacity, l.textSize, l.addWidget],
      path: '/section/${SettingsSection.widget.name}',
    ),
  (
    group: 3,
    icon: const Icon(Icons.dark_mode_outlined),
    title: l.fasting,
    contents: [l.suhoorReminder, l.iftarReminder, l.fastingDays, l.askOnHome],
    path: '/section/${SettingsSection.fasting.name}',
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
      l.haptics,
      l.hapticStrength,
      l.hapticMilestones,
      l.dailyReset,
    ],
    path: '/section/${SettingsSection.athkar.name}',
  ),
  (
    group: 3,
    icon: const DrawnIcon(Glyph.book),
    title: l.navQuran,
    contents: [
      l.textSize,
      l.font,
      l.readingLayout,
      l.pageColor,
      l.showZad,
      l.dailyGoal,
      l.dhikrThird,
      l.timePerDay,
      l.keepAwake,
      l.resumeReading,
    ],
    path: '/section/${SettingsSection.quran.name}',
  ),
  (
    group: 1,
    icon: const Icon(Icons.calendar_month_outlined),
    title: l.hijriCalendar,
    contents: [l.calendarSystem, l.dayAdjustment],
    path: '/section/${SettingsSection.hijri.name}',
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
    path: '/section/${SettingsSection.data.name}',
  ),
  (
    group: 4,
    icon: const Icon(Icons.info_outlined),
    title: l.about,
    contents: [l.version, l.licenses, l.credits],
    path: '/section/${SettingsSection.about.name}',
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
    final settings = ref.watch(settingsProvider);
    // What is chosen now, where one value sums the page up.
    final values = {
      '/location': settings.place?.nameFor(settings.display.language.code),
      '/section/${SettingsSection.calculation.name}':
          settings.calculation.method.label,
      '/section/${SettingsSection.display.name}':
          settings.display.language.nativeName,
      '/section/${SettingsSection.appearance.name}':
          switch (settings.appearance.themeMode) {
            AppThemeMode.system => l10n.themeSystem,
            AppThemeMode.light => l10n.themeLight,
            AppThemeMode.dark => l10n.themeDark,
          },
      '/section/${SettingsSection.hijri.name}': switch (settings.hijri.system) {
        HijriSystem.ummAlQura => l10n.ummAlQura,
        HijriSystem.tabular => l10n.tabular,
      },
    };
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
            if (entries.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l10n.noResults, textAlign: TextAlign.center),
              ),
          ],
        ),
      ],
    );
  }
}
