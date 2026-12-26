import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';

/// The accent while the day sets it, by the time that began last. Each has the
/// hue of the sky then, and is easy to tell from the ones beside it.
const dayAccents = {
  Prayer.fajr: 0xFF834C75,
  Prayer.sunrise: 0xFF236488,
  Prayer.dhuhr: AppearanceSettings.defaultSeed,
  Prayer.asr: 0xFF7F5610,
  Prayer.maghrib: 0xFF904A43,
  Prayer.isha: 0xFF5C5891,
};

extension DayAccent on AppearanceSettings {
  /// With the accent that shows after [time]. Without a place there are no
  /// times, and the accent stays the one that was picked.
  AppearanceSettings at(Prayer? time) =>
      followsDay && time != null ? copyWith(seedColor: dayAccents[time]) : this;
}
