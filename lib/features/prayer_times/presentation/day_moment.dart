import 'package:ascend/core/drawn_icons.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:material_ui/material_ui.dart';

/// The icon of each time of day. The names match [Prayer] and [ExtraTime].
enum DayMoment {
  fajr(DrawnIcon(Glyph.dawn)),
  sunrise(DrawnIcon(Glyph.sunrise)),
  duha(DrawnIcon(Glyph.morningSun)),
  dhuhr(Icon(Icons.light_mode_outlined)),
  asr(DrawnIcon(Glyph.afternoonSun)),
  maghrib(DrawnIcon(Glyph.sunset)),
  isha(Icon(Icons.dark_mode_outlined)),
  midnight(DrawnIcon(Glyph.midnight)),
  lastThird(DrawnIcon(Glyph.lastThird));

  new(this.icon);

  /// Sized and coloured by the [IconTheme].
  final Widget icon;

  static DayMoment ofPrayer(Prayer prayer) => values.byName(prayer.name);
  static DayMoment ofExtra(ExtraTime time) => values.byName(time.name);
}
