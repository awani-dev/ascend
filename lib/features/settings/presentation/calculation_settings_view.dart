import 'dart:async';

import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/controls/slider_tile.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CalculationSettingsView extends ConsumerWidget {
  const new({super.key});

  /// The minutes that the user's mosque differs by have nothing to do with the
  /// method, so they stay. So do the angles of their own.
  void _useSuggested(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final AppSettings(:calculation, :place) = ref.read(settingsProvider);
    final usual = CalculationSettings.suggestedFor(place?.countryCode);
    final suggested = calculation.copyWith(
      method: usual.method,
      madhab: usual.madhab,
      highLatitude: usual.highLatitude,
    );
    // The undo works after this page has closed too.
    final notifier = ref.read(settingsProvider.notifier);
    void set(CalculationSettings value) =>
        unawaited(notifier.change((s) => s.copyWith(calculation: value)));
    set(suggested);
    ScaffoldMessenger.of(context).say(
      '${l10n.method}: ${ref.formatter(context).method(suggested.method)}',
      action: (label: l10n.undo, onTap: () => set(calculation)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider);
    final AppSettings(:calculation, :notifications) = settings;
    void setNotifications(
      NotificationSettings Function(NotificationSettings) change,
    ) => ref.change((s) => s.copyWith(notifications: change(s.notifications)));
    void set(CalculationSettings value) =>
        ref.change((s) => s.copyWith(calculation: value));
    return SettingsColumn(
      children: [
        ChoiceTile<PrayerMethod>(
          label: l10n.method,
          value: calculation.method,
          hint: l10n.methodHint,
          options: {for (final m in PrayerMethod.values) m: format.method(m)},
          onChanged: (m) => set(calculation.copyWith(method: m)),
        ),
        if (calculation.method == PrayerMethod.custom) ...[
          for (final (label, angle, usual, change) in [
            (
              l10n.fajrAngle,
              calculation.fajrAngle,
              CalculationSettings.defaultFajrAngle,
              (double v) => calculation.copyWith(fajrAngle: v),
            ),
            (
              l10n.ishaAngle,
              calculation.ishaAngle,
              CalculationSettings.defaultIshaAngle,
              (double v) => calculation.copyWith(ishaAngle: v),
            ),
          ])
            SliderTile(
              label: label,
              value: angle,
              format: (v) => format.digits('${v.toStringAsFixed(1)}°'),
              min: CalculationSettings.minAngle,
              max: CalculationSettings.maxAngle,
              step: 0.5,
              defaultValue: usual,
              onChanged: (v) => set(change(v)),
            ),
          Text(l10n.ownAnglesHint),
        ],
        ChoiceTile<AsrMadhab>(
          label: l10n.madhab,
          hint: l10n.madhabHint,
          value: calculation.madhab,
          options: {
            AsrMadhab.shafi: l10n.madhabShafi,
            AsrMadhab.hanafi: l10n.madhabHanafi,
          },
          onChanged: (m) => set(calculation.copyWith(madhab: m)),
        ),
        ChoiceTile<HighLatitudeMode>(
          label: l10n.highLatitude,
          hint: l10n.shortNightsHint,
          value: calculation.highLatitude,
          options: {
            HighLatitudeMode.automatic: l10n.automatic,
            HighLatitudeMode.middleOfNight: l10n.middleOfNight,
            HighLatitudeMode.seventhOfNight: l10n.seventhOfNight,
            HighLatitudeMode.twilightAngle: l10n.twilightAngle,
          },
          onChanged: (m) => set(calculation.copyWith(highLatitude: m)),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => _useSuggested(context, ref),
            child: Text(l10n.useSuggested),
          ),
        ),
        SettingsHeading(l10n.adjustments),
        Text(l10n.adjustmentsHint),
        for (final prayer in Prayer.values)
          StepperTile(
            label: format.prayer(prayer),
            value: calculation.adjustmentFor(prayer),
            text: format.shift(calculation.adjustmentFor(prayer)),
            min: -CalculationSettings.maxAdjustment,
            max: CalculationSettings.maxAdjustment,
            defaultValue: 0,
            onChanged: (value) => set(
              calculation.copyWith(
                adjustments: {...calculation.adjustments, prayer: value},
              ),
            ),
          ),
        SettingsHeading(l10n.jumuah),
        SettingSwitch(
          title: l10n.hasJumuah,
          subtitle: l10n.hasJumuahHint,
          value: notifications.hasJumuah,
          onChanged: (v) => setNotifications((s) => s.copyWith(hasJumuah: v)),
        ),
        if (notifications.hasJumuah)
          ..._fixedTime(
            l10n,
            title: l10n.sermonFixed,
            hint: l10n.fixedTimeHint,
            value: notifications.jumuahAt,
            onChanged: (at) =>
                setNotifications((s) => s.copyWith(jumuahAt: () => at)),
          ),
        SettingsHeading(l10n.iqama),
        Text(l10n.iqamaHint),
        ..._fixedTime(
          l10n,
          title: l10n.dhuhrFixed,
          hint: '${l10n.fixedTimeHint} ${l10n.dhuhrFixedHint}',
          value: notifications.dhuhrAt,
          onChanged: (at) =>
              setNotifications((s) => s.copyWith(dhuhrAt: () => at)),
        ),
        for (final prayer in Prayer.obligatory)
          if (prayer != Prayer.dhuhr || notifications.dhuhrAt == null)
            SliderTile(
              label: format.prayer(prayer),
              value: (notifications.iqamaOffsets[prayer] ?? 0).toDouble(),
              format: (v) => v == 0 ? l10n.off : format.minutes(v.round()),
              min: 0,
              max: 90,
              defaultValue: 0,
              onChanged: (value) => setNotifications(
                (s) => s.copyWith(
                  iqamaOffsets: {
                    for (final e in s.iqamaOffsets.entries)
                      if (e.key != prayer) e.key: e.value,
                    if (value > 0) prayer: value.round(),
                  },
                ),
              ),
            ),
      ],
    );
  }

  /// A function that returns rows, as each one is a row of the card.
  static List<Widget> _fixedTime(
    AppLocalizations l10n, {
    required String title,
    required String hint,
    required MinuteOfDay? value,
    required ValueChanged<MinuteOfDay?> onChanged,
  }) => [
    SettingSwitch(
      title: title,
      value: value != null,
      onChanged: (on) => onChanged(on ? const MinuteOfDay(13 * 60) : null),
    ),
    if (value != null) ...[
      TimeTile(label: l10n.fixedTime, value: value, onChanged: onChanged),
      Text(hint),
    ],
  ];
}
