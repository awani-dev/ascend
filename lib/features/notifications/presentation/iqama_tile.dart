import 'dart:async';

import 'package:ascend/core/controls/choice_chips.dart';
import 'package:ascend/core/controls/number_tiles.dart';
import 'package:ascend/core/controls/setting_row.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/core/sheet.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/core/tokens.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/presentation/offset_chips.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// When [prayer] begins in the user's mosque, in one row that opens the choice.
class IqamaTile extends ConsumerWidget {
  const new(this.prayer, {this.label, super.key});

  final Prayer prayer;

  /// The name of the prayer, where several stand below each other.
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    final offset = settings.iqamaOffsets[prayer];
    final time = settings.iqamaTimes[prayer];
    final rule = settings.ruleFor(prayer);
    final reminders = settings.hasIqama(prayer) && rule.enabled
        ? rule.beforeIqama
        : const <int>{};
    final minutes = [
      for (final m in reminders.toList()..sort()) format.minutes(m),
    ].join(format.listSeparator);
    return SettingRow(
      label: label ?? l10n.iqama,
      value: time != null
          ? format.minuteOfDay(time)
          : offset != null
          ? l10n.minutesAfterAdhan(format.minutes(offset))
          : l10n.off,
      hint: reminders.isEmpty ? null : '${l10n.beforeIqama}: $minutes',
      onTap: () =>
          unawaited(showSheet<void>(context, (_) => _IqamaSheet(prayer))),
    );
  }
}

enum _Kind { off, afterAdhan, byClock }

class _IqamaSheet extends ConsumerWidget {
  const new(this.prayer);

  static const _usualOffset = 15;

  final Prayer prayer;

  /// A quarter of an hour after the time begins, on a multiple of five.
  MinuteOfDay _usualTime(WidgetRef ref) {
    final schedule = ref.read(prayerScheduleProvider);
    final at = schedule?.day(ref.read(todayProvider)).valueOrNull?[prayer];
    if (schedule == null || at == null) return const MinuteOfDay(13 * 60);
    final clock = ref
        .read(servicesProvider)
        .zones
        .wallClock(at, schedule.place.zoneId);
    final minute = (MinuteOfDay.of(clock).value + _usualOffset + 4) ~/ 5 * 5;
    return MinuteOfDay(minute % (24 * 60));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    final settings = ref.watch(settingsProvider.select((s) => s.notifications));
    void set(NotificationSettings value) =>
        ref.change((s) => s.copyWith(notifications: value));
    final offset = settings.iqamaOffsets[prayer];
    final time = settings.iqamaTimes[prayer];
    final rule = settings.ruleFor(prayer);
    void remind(Set<int> minutes) => set(
      settings.copyWith(
        overrides: {
          ...settings.overrides,
          prayer: rule.enabled
              ? rule.copyWith(beforeIqama: minutes)
              // Whoever wants no other reminder gets only this one.
              : rule.copyWith(
                  enabled: true,
                  before: const {},
                  atTime: false,
                  after: const {},
                  beforeIqama: minutes,
                ),
        },
      ),
    );
    final reminders = rule.enabled ? rule.beforeIqama : const <int>{};
    return PartSheet(
      title: '${l10n.iqama} · ${format.prayer(prayer)}',
      hint: l10n.iqamaHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoiceChips(
            {
              _Kind.off: l10n.off,
              _Kind.afterAdhan: l10n.afterAdhan,
              _Kind.byClock: l10n.fixedTime,
            },
            chosen: time != null
                ? _Kind.byClock
                : offset != null
                ? _Kind.afterAdhan
                : _Kind.off,
            onChosen: (kind) => set(switch (kind) {
              _Kind.off => settings.withIqama(prayer),
              _Kind.afterAdhan => settings.withIqama(
                prayer,
                offset: offset ?? _usualOffset,
              ),
              _Kind.byClock => settings.withIqama(
                prayer,
                time: time ?? _usualTime(ref),
              ),
            }),
          ),
          if (time != null) ...[
            TimeTile(
              label: l10n.fixedTime,
              value: time,
              onChanged: (value) =>
                  set(settings.withIqama(prayer, time: value)),
            ),
            HintText(l10n.iqamaFixedHint),
          ] else if (offset != null) ...[
            const SizedBox(height: Space.lg),
            NumberTiles(
              label: l10n.afterAdhan,
              values: const [5, 10, 15, 20, 30],
              value: offset,
              min: 1,
              max: 90,
              text: format.minutes,
              short: format.shortDuration,
              onChanged: (value) =>
                  set(settings.withIqama(prayer, offset: value)),
            ),
          ],
          if (settings.hasIqama(prayer)) ...[
            const SizedBox(height: Space.lg),
            OffsetChips(
              label: l10n.beforeIqama,
              choices: const [5, 10, 15, 20],
              values: reminders,
              onChanged: remind,
            ),
          ],
        ],
      ),
    );
  }
}

/// The sermon on Friday, where the mosque holds it at a fixed time.
class SermonTile extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = ref.watch(
      settingsProvider.select((s) => s.notifications.jumuahAt),
    );
    return SettingRow(
      label: l10n.sermon,
      value: at == null ? l10n.off : ref.formatter(context).minuteOfDay(at),
      onTap: () =>
          unawaited(showSheet<void>(context, (_) => const _SermonSheet())),
    );
  }
}

class _SermonSheet extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = ref.watch(
      settingsProvider.select((s) => s.notifications.jumuahAt),
    );
    void set(MinuteOfDay? value) => ref.change(
      (s) => s.copyWith(
        notifications: s.notifications.copyWith(jumuahAt: () => value),
      ),
    );
    return PartSheet(
      title: '${l10n.sermon} · ${l10n.jumuah}',
      hint: l10n.fixedTimeHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChoiceChips(
            {false: l10n.off, true: l10n.fixedTime},
            chosen: at != null,
            onChosen: (isOn) =>
                set(isOn ? at ?? const MinuteOfDay(13 * 60) : null),
          ),
          if (at != null)
            TimeTile(label: l10n.fixedTime, value: at, onChanged: set),
        ],
      ),
    );
  }
}
