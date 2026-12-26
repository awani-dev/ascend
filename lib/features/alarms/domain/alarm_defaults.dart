import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';

/// Values given to newly created alarms, plus the shared volume settings.
final class AlarmDefaults {
  const new({
    this.soundId = 'dawn',
    this.snooze = const Minutes(9),
    this.challenge = DismissChallenge.none,
    this.rampSeconds = 30,
    this.volume = 100,
  });

  factory fromJson(Map<String, Object?> json) => AlarmDefaults(
    soundId: json['sound']! as String,
    snooze: Minutes((json['snooze']! as int).clamp(1, 60)),
    challenge: DismissChallenge.values.byName(json['challenge']! as String),
    rampSeconds: (json['ramp']! as int).clamp(0, 120),
    volume: (json['volume']! as int).clamp(minVolume, 100),
  );

  /// An alarm must never be set too quiet to hear.
  static const minVolume = 20;

  final String soundId;
  final Minutes snooze;
  final DismissChallenge challenge;
  final int rampSeconds;

  /// Percent of the phone's own alarm volume.
  final int volume;

  AlarmDefaults copyWith({
    String? soundId,
    Minutes? snooze,
    DismissChallenge? challenge,
    int? rampSeconds,
    int? volume,
  }) => AlarmDefaults(
    soundId: soundId ?? this.soundId,
    snooze: snooze ?? this.snooze,
    challenge: challenge ?? this.challenge,
    rampSeconds: rampSeconds ?? this.rampSeconds,
    volume: volume ?? this.volume,
  );

  Map<String, Object?> toJson() => {
    'sound': soundId,
    'snooze': snooze.value,
    'challenge': challenge.name,
    'ramp': rampSeconds,
    'volume': volume,
  };
}
