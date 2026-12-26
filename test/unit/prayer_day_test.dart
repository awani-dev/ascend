import 'package:ascend/core/time.dart';
import 'package:ascend/features/prayer_times/domain/calculation.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/prayer_times/domain/prayer_day.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  group('Duha', () {
    test('is inside the morning, away from sunrise and the zenith', () {
      for (final place in [algiers, newYork]) {
        final schedule = scheduleIn(place);
        for (var month = 1; month <= 12; month++) {
          final day = schedule.day(CivilDate(2026, month, 15)).valueOrNull!;
          final (:start, :end) = day.duha!;
          expect(
            start.difference(day[Prayer.sunrise]).inMinutes,
            inInclusiveRange(12, 18),
          );
          expect(
            day[Prayer.dhuhr].difference(end).inMinutes,
            inInclusiveRange(9, 20),
          );
        }
      }
    });

    test('a correction to Dhuhr does not extend it', () {
      final date = CivilDate(2026, 12, 22);
      final plain = scheduleIn(algiers).day(date).valueOrNull!;
      final adjusted = scheduleIn(
        algiers,
        settings: const CalculationSettings(adjustments: {Prayer.dhuhr: 7}),
      ).day(date).valueOrNull!;
      expect(
        adjusted[Prayer.dhuhr].difference(plain[Prayer.dhuhr]).inMinutes,
        7,
      );
      expect(adjusted.duha, plain.duha);
    });
  });

  group('forbidden prayer times', () {
    test('surround sunrise, noon and sunset, and leave Duha free', () {
      for (final place in [algiers, newYork]) {
        final schedule = scheduleIn(place);
        for (var month = 1; month <= 12; month++) {
          final day = schedule.day(CivilDate(2026, month, 15)).valueOrNull!;
          final [afterFajr, sunrise, noon, afterAsr, sunset] = day.forbidden;
          expect(afterFajr.time, ForbiddenTime.afterFajr);
          expect(afterFajr.start, day[Prayer.fajr]);
          expect(afterFajr.end, sunrise.start);
          expect(afterAsr.time, ForbiddenTime.afterAsr);
          expect(afterAsr.start, day[Prayer.asr]);
          expect(afterAsr.end, sunset.start);
          // One goes over into the next.
          expect(day.forbiddenUntil(day[Prayer.fajr]), sunrise.end);
          expect(day.forbiddenUntil(day[Prayer.asr]), day[Prayer.maghrib]);
          expect(day.forbiddenUntil(noon.start), day[Prayer.dhuhr]);
          expect(day.forbiddenUntil(day[Prayer.dhuhr]), isNull);
          expect(day.forbiddenUntil(day[Prayer.maghrib]), isNull);
          expect(sunrise.time, ForbiddenTime.sunrise);
          expect(sunrise.start, day[Prayer.sunrise]);
          expect(sunrise.end, day.duha!.start);
          expect(noon.time, ForbiddenTime.noon);
          expect(noon.start, day.duha!.end);
          expect(noon.end, day[Prayer.dhuhr]);
          expect(sunset.time, ForbiddenTime.sunset);
          expect(sunset.start.isAfter(day[Prayer.asr]), isTrue);
          expect(sunset.end, day[Prayer.maghrib]);
          expect(
            sunset.end.difference(sunset.start).inMinutes,
            inInclusiveRange(15, 18),
          );
        }
      }
    });

    test('begin with the sun, whatever corrections the user made', () {
      final date = CivilDate(2026, 12, 22);
      final plain = scheduleIn(algiers).day(date).valueOrNull!;
      final adjusted = scheduleIn(
        algiers,
        settings: const CalculationSettings(
          adjustments: {Prayer.sunrise: 5, Prayer.dhuhr: 7, Prayer.maghrib: 3},
        ),
      ).day(date).valueOrNull!;
      expect(
        [for (final time in adjusted.forbidden) time.start],
        [for (final time in plain.forbidden) time.start],
      );
      // They last until the prayer the user sees.
      expect(adjusted.forbidden[2].end, adjusted[Prayer.dhuhr]);
      expect(adjusted.forbidden[4].end, adjusted[Prayer.maghrib]);
    });
  });
}
