import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/core/hues.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:material_ui/material_ui.dart';

/// The icon of each time of day. The names match [Prayer] and [ExtraTime].
enum DayMoment {
  fajr(DrawnIcon(Glyph.dawn), Hue.blue),
  sunrise(DrawnIcon(Glyph.sunrise), Hue.orange),
  duha(DrawnIcon(Glyph.morningSun), Hue.amber),
  dhuhr(Icon(Icons.light_mode_outlined), Hue.amber),
  asr(DrawnIcon(Glyph.afternoonSun), Hue.orange),
  maghrib(DrawnIcon(Glyph.sunset), Hue.rose),
  isha(Icon(Icons.dark_mode_outlined), Hue.violet),
  midnight(DrawnIcon(Glyph.midnight), Hue.violet),
  lastThird(DrawnIcon(Glyph.lastThird), Hue.blue);

  new(this.icon, this.hue);

  /// Sized and coloured by the [IconTheme].
  final Widget icon;
  final Hue hue;

  static DayMoment ofPrayer(Prayer prayer) => values.byName(prayer.name);
  static DayMoment ofExtra(ExtraTime time) => values.byName(time.name);
}
