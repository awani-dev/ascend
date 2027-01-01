import 'dart:async';

import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/alarms/presentation/alarm_suggestions.dart';
import 'package:ascend/features/alarms/presentation/alarms_controller.dart';
import 'package:ascend/features/location/presentation/location_screen.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The languages of the app, the phone's own first.
class LanguageStep extends ConsumerWidget {
  const new({required this.onChanged, super.key});
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phone = AppLanguage.fromCode(
      WidgetsBinding.instance.platformDispatcher.locale.languageCode,
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: RadioGroup<AppLanguage>(
        groupValue: ref.watch(
          settingsProvider.select((s) => s.display.language),
        ),
        onChanged: (language) => onChanged(language!),
        child: Column(
          children: [
            // The phone's own language needs no search.
            for (final language in {phone, ...AppLanguage.values})
              RadioListTile(value: language, title: Text(language.nativeName)),
          ],
        ),
      ),
    );
  }
}

/// The chosen place, and the ways to choose one.
class LocationStep extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final place = ref.watch(settingsProvider.select((s) => s.place));
    final language = context.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (place != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.check_outlined),
              title: Text(place.nameFor(language)),
              subtitle: Text(zoneLabel(context.l10n, place.zoneId)),
            ),
          ),
        SettingsColumn(
          children: [
            LocationPicker(
              onPicked: (place) => ref
                  .read(settingsProvider.notifier)
                  .setPlace(place, suggestMethod: true),
            ),
          ],
        ),
      ],
    );
  }
}

/// The first of the ready-made alarms. It is off, so nothing rings that was
/// not asked for.
class AlarmStep extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final saved = ref.watch(alarmsProvider);
    final controller = ref.read(alarmsProvider.notifier);
    final offer = fajrSuggestion(controller.draft());
    // Found again after going back, or after leaving the setup half done.
    final set = saved.value
        ?.where(
          (alarm) =>
              alarm.enabled &&
              alarm.anchor == offer.anchor &&
              alarm.offset == offer.offset,
        )
        .firstOrNull;
    final zone = ref.watch(prayerScheduleProvider)?.place.zoneId;
    final next = controller.nextTrigger(offer);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Space.lg,
              vertical: Space.xs,
            ),
            title: Text(format.alarmRule(offer)),
            subtitle: Text(
              [
                format.repeat(offer.repeat),
                if (next != null && zone != null) format.time(next, zone),
              ].join(' · '),
            ),
            value: set != null,
            onChanged: !saved.hasValue
                ? null
                : (on) => unawaited(
                    on ? controller.save(offer) : controller.delete(set!.id),
                  ),
          ),
        ),
        const SizedBox(height: Space.md),
        HintText(context.l10n.wakeForFajrHint),
      ],
    );
  }
}

/// How the times are calculated, and what that gives today.
class MethodStep extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final calculation = ref.watch(
      settingsProvider.select((s) => s.calculation),
    );
    final schedule = ref.watch(prayerScheduleProvider);
    final day = schedule?.day(ref.watch(todayProvider)).valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceTile<PrayerMethod>(
          label: l10n.method,
          value: calculation.method,
          options: {
            // Own angles are set in the settings.
            for (final m in PrayerMethod.values)
              if (m != PrayerMethod.custom) m: format.method(m),
          },
          onChanged: (m) => ref.change(
            (s) => s.copyWith(calculation: s.calculation.copyWith(method: m)),
          ),
        ),
        ChoiceTile<AsrMadhab>(
          label: l10n.madhab,
          value: calculation.madhab,
          options: {
            AsrMadhab.shafi: l10n.madhabShafi,
            AsrMadhab.hanafi: l10n.madhabHanafi,
          },
          onChanged: (m) => ref.change(
            (s) => s.copyWith(calculation: s.calculation.copyWith(madhab: m)),
          ),
        ),
        if (day != null) ...[
          SettingsHeading(l10n.today),
          for (final prayer in Prayer.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      format.prayer(prayer, weekday: day.date.weekday),
                    ),
                  ),
                  Text(format.time(day[prayer], schedule!.place.zoneId)),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
