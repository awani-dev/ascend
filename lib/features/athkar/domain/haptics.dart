/// What a vibration while counting tells the user.
enum HapticCue {
  /// One repetition.
  count,

  /// Undo, start again, or another dhikr.
  change,

  /// A phrase is finished and the next one starts, such as after 33.
  milestone,

  /// The whole round is finished.
  complete;

  bool get isMilestone => this == milestone || this == complete;
}

final class HapticSettings {
  const new({
    this.enabled = true,
    this.intensity = defaultIntensity,
    this.milestonesOnly = false,
    this.followSystem = false,
  });

  factory fromJson(Map<String, Object?> json) => HapticSettings(
    enabled: json['enabled']! as bool,
    intensity: (json['intensity']! as int).clamp(0, 100),
    milestonesOnly: json['milestonesOnly']! as bool,
    // Missing in settings saved by earlier versions.
    followSystem: json['followSystem'] as bool? ?? false,
  );

  static const defaultIntensity = 60;

  final bool enabled;

  /// Strength in percent. 0 is off.
  final int intensity;

  /// Leaves out single counts, undo and switching.
  final bool milestonesOnly;

  /// Stays still while touch vibration is off in the system settings. Off by
  /// default, because many phones come with it off. Android only.
  final bool followSystem;

  /// How strongly to give [cue], from 1 to 100, or null for not at all.
  int? strengthOf(HapticCue cue) =>
      !enabled || intensity == 0 || (milestonesOnly && !cue.isMilestone)
      ? null
      : intensity;

  HapticSettings copyWith({
    bool? enabled,
    int? intensity,
    bool? milestonesOnly,
    bool? followSystem,
  }) => HapticSettings(
    enabled: enabled ?? this.enabled,
    intensity: intensity ?? this.intensity,
    milestonesOnly: milestonesOnly ?? this.milestonesOnly,
    followSystem: followSystem ?? this.followSystem,
  );

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'intensity': intensity,
    'milestonesOnly': milestonesOnly,
    'followSystem': followSystem,
  };
}

/// Keeps vibrations from piling up when the user counts fast. A dropped pulse
/// never drops the count.
final class HapticThrottle {
  /// The shortest time between two pulses that still feel like two.
  static const gap = Duration(milliseconds: 45);

  /// A finished round must not be cut short by the next count.
  static const milestoneGap = Duration(milliseconds: 220);

  Duration _freeAt = Duration.zero;

  /// Whether [cue] may play at [now], a time that only moves forward.
  bool allows(HapticCue cue, Duration now) {
    // Milestones carry meaning, so they always play.
    if (!cue.isMilestone && now < _freeAt) return false;
    _freeAt = now + (cue.isMilestone ? milestoneGap : gap);
    return true;
  }
}
