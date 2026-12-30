import 'dart:async';
import 'dart:math';

import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/haptic_player.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/messages.dart';
import 'package:ascend/core/motion.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/notifications/domain/notification_settings.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/notifications/presentation/reminders_off_notice.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The bell of [prayer] on [day] only. After that day the settings count again.
/// Once the prayer has passed today, it is the bell of tomorrow's.
class PrayerBell extends ConsumerWidget {
  const new({
    required this.prayer,
    required this.day,
    required this.color,
    super.key,
  });

  final Prayer prayer;
  final PrayerDay day;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final format = ref.formatter(context);
    final today = ref.watch(todayProvider);
    final hasPassed = !ref.watch(
      nowProvider.select((now) => now.isBefore(day[prayer])),
    );
    if (hasPassed && day.date != today) return const SizedBox(width: 48);
    final date = hasPassed ? today.addDays(1) : day.date;
    final daysAway = date.differenceInDays(today);
    return _BellButton(
      name: format.prayer(prayer, weekday: date.weekday),
      when: daysAway <= 1
          ? context.l10n.inDays(daysAway)
          : format.shortDate(date),
      mode: ref.watch(
        settingsProvider.select((s) => s.notifications.bell(date, prayer)),
      ),
      silentName: context.l10n.deliverySilent,
      vibration: (settings) => settings.usualRule(date, prayer).vibration,
      change: (settings, mode) =>
          settings.withBell(date, prayer, mode, today: today),
      note: (settings) => settings.changedBell(date, prayer) == null
          ? null
          : context.l10n.bellOneDay,
      color: color,
    );
  }
}

/// The bell of [time] for every day. These reminders are off until wanted.
class ExtraTimeBell extends ConsumerWidget {
  const new({required this.time, required this.color, super.key});

  final ExtraTime time;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) => _BellButton(
    name: ref.formatter(context).extra(time),
    when: context.l10n.everyDay,
    mode: ref.watch(
      settingsProvider.select((s) => s.notifications.extraBell(time)),
    ),
    silentName: context.l10n.off,
    // The switch that makes every reminder vibrate leaves no sound here.
    hasSound: !ref.watch(
      settingsProvider.select((s) => s.notifications.vibrateOnly),
    ),
    vibration: (settings) => settings.extraRule(time).vibration,
    change: (settings, mode) => settings.withExtraBell(time, mode),
    color: color,
  );
}

/// Each tap goes on from sound to vibration to silence, and says so.
class _BellButton extends ConsumerWidget {
  const new({
    required this.name,
    required this.when,
    required this.mode,
    required this.silentName,
    required this.vibration,
    required this.change,
    required this.color,
    this.note,
    this.hasSound = true,
  });

  final String name;
  final String when;
  final BellMode mode;
  final String silentName;
  final bool hasSound;
  final ReminderVibration Function(NotificationSettings) vibration;
  final NotificationSettings Function(NotificationSettings, BellMode) change;

  /// What to add when the bell has been changed.
  final String? Function(NotificationSettings changed)? note;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (!ref.watch(settingsProvider.select((s) => s.notifications.enabled))) {
      return IconButton(
        tooltip: '$name · ${l10n.remindersAreOff}',
        onPressed: () => ScaffoldMessenger.of(context).say(
          l10n.remindersAreOff,
          action: (label: l10n.turnOn, onTap: ref.turnOnReminders),
        ),
        icon: _BellIcon(mode: BellMode.silent, color: color),
      );
    }
    final device = ref.watch(servicesProvider).device;
    // On iPhone the system alone decides about vibration.
    final canVibrate =
        device.isAndroid && (ref.watch(canVibrateProvider).value ?? true);
    final modes = [
      if (hasSound) BellMode.sound,
      if (canVibrate) BellMode.vibrate,
      BellMode.silent,
    ];
    final next = modes[(modes.indexOf(mode) + 1) % modes.length];
    String nameOf(BellMode mode) => switch (mode) {
      BellMode.sound => l10n.deliveryStandard,
      BellMode.vibrate => l10n.deliveryVibrate,
      BellMode.silent => silentName,
    };
    String describe(BellMode mode) => [name, nameOf(mode), when].join(' · ');
    final button = IconButton(
      tooltip: describe(mode),
      onPressed: () {
        final settings = ref.read(settingsProvider).notifications;
        // Another day or page may have taken the place of this button by the
        // time of the undo.
        final notifier = ref.read(settingsProvider.notifier);
        unawaited(
          notifier.change(
            (s) => s.copyWith(notifications: change(s.notifications, next)),
          ),
        );
        // Lets the user feel what will come.
        if (next == BellMode.vibrate) {
          unawaited(device.previewVibration(vibration(settings).orNormal));
        }
        ScaffoldMessenger.of(context).say(
          [describe(next), ?note?.call(change(settings, next))].join('\n'),
          action: (
            label: l10n.undo,
            onTap: () => unawaited(
              notifier.change(
                (s) => s.copyWith(
                  notifications: s.notifications.copyWith(
                    bells: settings.bells,
                    extras: settings.extras,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      icon: _BellIcon(mode: mode, color: color),
    );
    return MergeSemantics(
      child: Semantics(hint: l10n.changeTo(nameOf(next)), child: button),
    );
  }
}

class _BellIcon extends StatelessWidget {
  const new({required this.mode, required this.color});
  final BellMode mode;
  final Color color;

  @override
  Widget build(BuildContext context) => IconTheme.merge(
    // A bell that is silent has no colour.
    data: IconThemeData(
      color: mode == BellMode.silent ? color : Hue.amber.of(context).ink,
    ),
    child: AnimatedSwitcher(
      duration: Motion.of(context, Motion.medium),
      // The new icon swings and comes to rest.
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: AnimatedBuilder(
          animation: animation,
          builder: (_, child) => Transform.rotate(
            angle: sin(animation.value * 4 * pi) * (1 - animation.value) * 0.3,
            alignment: const Alignment(0, -0.7),
            child: child,
          ),
          child: child,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey(mode),
        child: switch (mode) {
          BellMode.sound => const DrawnIcon(Glyph.bell),
          BellMode.vibrate => const Icon(Icons.vibration_outlined),
          BellMode.silent => const DrawnIcon(Glyph.bellSilent),
        },
      ),
    ),
  );
}
