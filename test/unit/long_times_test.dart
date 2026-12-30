import 'package:ascend/core/format.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/notifications/presentation/preview_frame.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fakes.dart';

void main() {
  setUpAll(initializeDateFormatting);

  Formatter formatter(AppLanguage language) => Formatter(
    lookupAppLocalizations(Locale(language.code)),
    DisplaySettings(language: language),
    zones,
    phoneUses24Hours: true,
  );

  test('nobody has to count 222 minutes', () {
    final english = formatter(AppLanguage.english);
    expect(english.minutes(45), '45 minutes');
    expect(english.minutes(60), '1 hour');
    expect(english.minutes(222), '3 hours 42 minutes');
    expect(
      english.alarmRule(const Alarm(id: AlarmId('a'), offset: Minutes(222))),
      '3 hours 42 minutes before Fajr',
    );
    expect(formatter(AppLanguage.german).minutes(90), '1 Stunde 30 Minuten');
  });

  test('beside other times, AM and PM are small on either side', () {
    List<(String, double?)> parts(String time) => [
      for (final span in timeBesideOthers(
        time,
        const TextStyle(fontSize: 10),
      ).children!.cast<TextSpan>())
        if (span.text!.isNotEmpty) (span.text!, span.style?.fontSize),
    ];
    expect(parts('12:18 PM'), [('12:18', null), (' PM', 7.0)]);
    expect(parts('下午12:18'), [('下午', 7.0), ('12:18', null)]);
    expect(parts('٦:٢٦ ص'), [('٦:٢٦', null), (' ص', 7.0)]);
    expect(parts('18:26'), [('18:26', null)]);
  });
}
