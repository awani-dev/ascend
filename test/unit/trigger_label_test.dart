import 'package:ascend/core/data/tz_zone_service.dart';
import 'package:ascend/core/format.dart';
import 'package:ascend/features/onboarding_permissions/presentation/trigger_label.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/l10n/gen/app_localizations_en.dart';
import 'package:ascend/platform/device_platform.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('scheduled items are described in words', () {
    final format = Formatter(
      AppLocalizationsEn(),
      const DisplaySettings(),
      TzZoneService(),
      phoneUses24Hours: true,
    );
    String label(PendingKind kind, String id) =>
        triggerLabel((id: id, at: DateTime.utc(2026), kind: kind), format, []);

    const reminder = PendingKind.reminder;
    expect(
      label(reminder, '2026-12-22|maghrib|b15'),
      '15 minutes before Maghrib',
    );
    expect(label(reminder, '2026-12-22|maghrib|at'), 'Maghrib');
    expect(label(reminder, '2026-12-22|isha|a20'), '20 minutes after Isha');
    expect(label(reminder, '2026-12-22|athkar|morning'), 'Morning athkar');
    expect(
      label(reminder, '2026-12-22|fasting|suhoor45'),
      '45 minutes before Fajr',
    );
    expect(
      label(reminder, '2026-12-22|fasting|iftar15'),
      '15 minutes before Iftar',
    );
    expect(label(reminder, '2026-12-22|fasting|iftar'), 'Iftar');
    expect(
      label(PendingKind.refresh, '2026-12-22-isha'),
      'Countdown moves to the next prayer',
    );
    expect(label(PendingKind.silence, 'on-1'), 'Do Not Disturb turns on');
    expect(label(PendingKind.silence, 'off-2'), 'Do Not Disturb turns off');
    expect(label(PendingKind.alarm, 'deleted|1'), 'Alarms');
  });
}
