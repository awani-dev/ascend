import 'package:ascend/core/format.dart';
import 'package:ascend/features/alarms/domain/alarm_repeat.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  Formatter format(AppLanguage language) => Formatter(
    lookupAppLocalizations(Locale(language.code)),
    DisplaySettings(language: language),
    zones,
    phoneUses24Hours: true,
  );

  test('days in a row are written as a span', () {
    final english = format(AppLanguage.english);
    for (final (days, text) in [
      ({9, 10}, '9, 10'),
      ({15, 13, 14}, '13–15'),
      ({1, 3, 13, 14, 15, 27, 28}, '1, 3, 13–15, 27, 28'),
      (<int>{}, ''),
    ]) {
      expect(english.dayNumbers(days), text);
    }
  });

  test('well-known days of a month have a name', () {
    final english = format(AppLanguage.english);
    String text(int month, Set<int> days) =>
        english.repeat(YearlyRepeat(month, days, isHijri: true));
    expect(text(9, {for (var day = 1; day <= 30; day++) day}), 'Ramadan');
    expect(text(9, YearlyRepeat.lastTenDays), 'Last 10 days of Ramadan');
    expect(
      text(12, YearlyRepeat.firstTenDays),
      'First 10 days of Dhu al-Hijjah',
    );
    expect(text(1, {9, 10}), 'Yearly · 9, 10 Muharram');
    expect(
      english.repeat(const MonthlyRepeat({13, 14, 15}, isHijri: true)),
      'Each Hijri month: 13–15',
    );
  });

  test('every language names the last ten days with the month', () {
    for (final language in AppLanguage.values) {
      final f = format(language);
      final text = f.repeat(
        const YearlyRepeat(9, YearlyRepeat.lastTenDays, isHijri: true),
      );
      expect(text, contains(f.hijriMonth(9)), reason: language.name);
      expect(text, isNot(contains('{')), reason: language.name);
    }
  });
}
