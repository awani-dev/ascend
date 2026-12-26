import 'dart:async';

import 'package:ascend/core/providers.dart';
import 'package:ascend/features/athkar/domain/haptics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final hapticsProvider = Provider<HapticPlayer>(HapticPlayer.new);

/// False on devices without a vibration motor.
final canVibrateProvider = FutureProvider<bool>(
  (ref) => ref.watch(servicesProvider).device.canVibrate(),
);

/// Vibrations while counting, as strong as the user wants them.
final class HapticPlayer {
  new(this._ref);

  final Ref _ref;
  final _throttle = HapticThrottle();
  final _time = Stopwatch()..start();

  void play(HapticCue cue) {
    final strength = _ref.read(settingsProvider).athkar.haptics.strengthOf(cue);
    if (strength == null || !_throttle.allows(cue, _time.elapsed)) return;
    unawaited(_send(cue, strength));
  }

  /// Shows how strong [strength] is, while the user picks it.
  void preview(int strength) {
    if (strength == 0 || !_throttle.allows(HapticCue.count, _time.elapsed)) {
      return;
    }
    unawaited(_send(HapticCue.count, strength));
  }

  Future<void> _send(HapticCue cue, int strength) async {
    try {
      await _ref
          .read(servicesProvider)
          .device
          .vibrate(
            cue,
            strength,
            followSystem: _ref
                .read(settingsProvider)
                .athkar
                .haptics
                .followSystem,
          );
    } on PlatformException {
      // Counting goes on without it.
    }
  }
}
