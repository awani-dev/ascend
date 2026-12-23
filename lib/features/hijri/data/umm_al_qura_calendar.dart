import 'package:ascend/core/result.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/hijri/domain/hijri.dart';
import 'package:hijri_core/hijri_core.dart' as core;

/// Umm al-Qura dates for 1318–1500 AH, from the `hijri_core` table.
final class UmmAlQuraCalendar implements HijriCalendarService {
  const new();

  @override
  Result<HijriDate> fromCivil(CivilDate date) =>
      switch (core.toHijri(date.asUtcMidnight)) {
        core.HijriDate(:final hy, :final hm, :final hd) => Ok(
          HijriDate(hy, hm, hd),
        ),
        null => const Err(HijriDateOutOfRange()),
      };
}

HijriCalendarService hijriCalendarFor(HijriSystem system) => switch (system) {
  HijriSystem.ummAlQura => const FallbackHijriCalendar(
    primary: UmmAlQuraCalendar(),
    fallback: TabularHijriCalendar(),
  ),
  HijriSystem.tabular => const TabularHijriCalendar(),
};
