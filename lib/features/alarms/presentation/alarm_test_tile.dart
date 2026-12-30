import 'dart:async';

import 'package:ascend/core/badges.dart';
import 'package:ascend/core/controls/setting_tiles.dart';
import 'package:ascend/core/controls/settings_column.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/core/providers.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// When the test alarm rings, or rings again after a snooze. The phone keeps
/// it, so it is still known after the app was closed.
final testAlarmProvider = FutureProvider.autoDispose<DateTime?>((ref) async {
  final pending = await ref.watch(servicesProvider).device.pending();
  return pending
      .where((trigger) => trigger.id.split('|').first == AlarmId.test.value)
      .firstOrNull
      ?.at;
});

/// Starts a test alarm, or shows how long is left and cancels it.
class AlarmTestTile extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<AlarmTestTile> createState() => _AlarmTestTileState();
}

class _AlarmTestTileState extends ConsumerState<AlarmTestTile> {
  late final AppLifecycleListener _lifecycle;

  /// Long enough to lock the phone.
  var _delay = 30;

  @override
  void initState() {
    super.initState();
    // It may have been snoozed outside the app.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(testAlarmProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final services = ref.read(servicesProvider);
    final replan = ref.read(replanProvider.notifier);
    await services.device.requestNotifications();
    // The phone rings with the stored choices, so store them first.
    await replan.runNow();
    final settings = await services.settings.load();
    await services.scheduler.startAlarmTest(
      services.clock.nowUtc().add(Duration(seconds: _delay)),
      settings,
    );
    if (mounted) ref.invalidate(testAlarmProvider);
  }

  Future<void> _cancel() async {
    await ref.read(servicesProvider).scheduler.cancelAlarmTest();
    if (mounted) ref.invalidate(testAlarmProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final format = ref.formatter(context);
    ref.listen(currentMinute, (_, _) => ref.invalidate(testAlarmProvider));
    final at = ref.watch(testAlarmProvider).value;
    final left = at == null
        ? null
        : ref.watch(nowProvider.select(at.difference));
    final isWaiting = left != null && left > Duration.zero;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: HintText(l10n.testAlarmHint),
        ),
        if (isWaiting)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const IconBadge(Icons.alarm_outlined, hue: Hue.orange),
            title: Text(
              l10n.ringsIn(format.countdown(left)),
              semanticsLabel: l10n.ringsIn(
                format.digits(l10n.seconds(left.inSeconds)),
              ),
            ),
          )
        else
          ChoiceTile<int>(
            label: l10n.testDelay,
            value: _delay,
            options: {
              for (final seconds in [10, 30])
                seconds: format.digits(l10n.seconds(seconds)),
              for (final minutes in [1, 5])
                minutes * 60: format.minutes(minutes),
            },
            onChanged: (value) => setState(() => _delay = value),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: isWaiting
              ? OutlinedButton.icon(
                  onPressed: () => unawaited(_cancel()),
                  icon: const Icon(Icons.close_outlined),
                  label: Text(l10n.cancelTest),
                )
              : FilledButton.tonalIcon(
                  onPressed: () => unawaited(_start()),
                  icon: const Icon(Icons.alarm_outlined),
                  label: Text(l10n.startTest),
                ),
        ),
      ],
    );
  }
}
