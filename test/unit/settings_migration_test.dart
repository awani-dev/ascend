import 'dart:convert';

import 'package:ascend/core/time.dart';
import 'package:ascend/features/notifications/domain/home_widget_settings.dart';
import 'package:ascend/features/notifications/domain/reminder_look.dart';
import 'package:ascend/features/notifications/domain/reminders.dart';
import 'package:ascend/features/prayer_times/domain/prayer.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_test/flutter_test.dart';

/// Exactly what version 1 wrote to the phone.
const _version1 = '''
{
  "schema": 1,
  "onboarded": true,
  "place": {
    "lat": 36.7538, "lon": 3.0588, "zone": "Africa/Algiers",
    "name": "Algiers", "nameAr": null, "country": "DZ", "source": "city"
  },
  "autoUpdateLocation": true,
  "calculation": {
    "method": "tunisian", "madhab": "shafi", "highLatitude": "automatic",
    "adjustments": {"dhuhr": 7, "maghrib": 3}
  },
  "display": {
    "language": "french", "use24Hour": true, "arabicDigits": false,
    "firstWeekday": 1
  },
  "appearance": {
    "themeMode": "dark", "pureBlack": true, "dynamicColor": true,
    "monochrome": true, "seedColor": 4281101923, "athkarFontSize": 31.4
  },
  "notifications": {
    "enabled": true,
    "persistent": {
      "enabled": true, "expanded": false, "lockScreen": true,
      "hijri": true, "place": false, "sunrise": true
    },
    "defaults": {
      "enabled": true, "before": [15], "atTime": true, "after": [],
      "delivery": "standard", "sound": "chime"
    },
    "overrides": {},
    "extras": {},
    "quietHours": [1380, 240],
    "silenceAdhan": false,
    "mutes": ["2026-12-23|asr"],
    "iqama": {"fajr": 25},
    "textSize": "large"
  },
  "alarmDefaults": {
    "sound": "soft", "snooze": 7, "challenge": "math", "ramp": 40
  },
  "athkar": {
    "morningEnd": "asr", "eveningStart": "asr", "eveningEnd": "isha",
    "haptics": false, "dailyReset": true,
    "morningReminder": 35, "eveningReminder": null
  },
  "quran": {"fontSize": 33.5, "keepAwake": false, "resume": true},
  "hijri": {"system": "ummAlQura", "adjustment": 1},
  "widget": {
    "theme": "light", "opacity": 40, "textSize": "small",
    "countdown": true, "hijri": false, "place": true, "prayers": true
  },
  "customSounds": {"custom_1.mp3": "My adhan"}
}
''';

Map<String, Object?> _saved() => jsonDecode(_version1) as Map<String, Object?>;

void main() {
  test('version 1 settings keep every choice', () {
    final s = AppSettings.tryParse(_saved()).valueOrNull!;

    // The preset became the size it stood for.
    expect(s.widget.textSize, 14);
    expect(s.widget.opacity, 40);
    expect(s.widget.nextStyle, HomeWidgetStyle.tiles);

    expect(s.place?.name, 'Algiers');
    expect(s.calculation.adjustmentFor(Prayer.dhuhr), 7);
    expect(s.calculation.adjustmentFor(Prayer.maghrib), 3);
    expect(s.display.language, AppLanguage.french);
    expect(s.appearance.themeMode, AppThemeMode.dark);
    // Monochrome was a switch above the wallpaper, and is now an accent.
    expect(s.appearance.seedColor, AppearanceSettings.monochromeSeed);
    expect(s.appearance.dynamicColor, isFalse);
    expect(s.notifications.iqamaOffsets, {Prayer.fajr: 25});
    expect(s.notifications.bells, {'2026-12-23|asr': BellMode.silent});
    expect(s.alarmDefaults.soundId, 'soft');
    expect(s.alarmDefaults.snooze, const Minutes(7));
    expect(s.alarmDefaults.rampSeconds, 40);
    expect(s.hijri.dayAdjustment, 1);
    expect(s.customSounds, {'custom_1.mp3': 'My adhan'});
  });

  test('the one fixed iqama of before goes on as that of Dhuhr', () {
    final old = _saved();
    final notifications = old['notifications']! as Map<String, Object?>
      ..remove('iqamaAt')
      ..['dhuhrAt'] = 13 * 60 + 15;
    (notifications['overrides']! as Map<String, Object?>).remove('dhuhr');
    final defaults = notifications['defaults']! as Map<String, Object?>
      ..remove('beforeIqama')
      ..['before'] = [20];
    expect(defaults, isNotEmpty);
    final (:settings, :lost) = AppSettings.recover(old);
    expect(lost, isEmpty);
    final read = settings.notifications;
    expect(read.iqamaTimes, {Prayer.dhuhr: const MinuteOfDay(13 * 60 + 15)});
    // Its reminder in advance was counted to that time, and still is.
    expect(read.ruleFor(Prayer.dhuhr).beforeIqama, {20});
    expect(read.ruleFor(Prayer.dhuhr).before, isEmpty);
    expect(read.ruleFor(Prayer.asr).before, {20});
    expect(read.jumuahRule?.before, {20});
  });

  test('what was saved about fasting is left out, and the rest is kept', () {
    final old = _saved()
      ..['fasting'] = {'askDaily': true, 'suhoor': 45}
      ..['home'] = {
        'order': ['dhikr', 'fasting', 'times', 'quran', 'memorize'],
        'hidden': ['fasting', 'quran'],
        'narrow': <String>[],
      };
    final (:settings, :lost) = AppSettings.recover(old);
    expect(lost, isEmpty);
    expect(settings.place?.name, 'Algiers');
    expect(settings.toJson(), isNot(contains('fasting')));
    expect(settings.toJson(), isNot(contains('home')));
  });

  test('what was saved about the Quran and athkar does no harm', () {
    final json =
        jsonDecode(jsonEncode(const AppSettings(onboarded: true).toJson()))
              as Map<String, Object?>
          ..remove('customFonts')
          ..['athkar'] = {'morningEnd': 'asr'}
          ..['quran'] = 'of any shape'
          ..['zad'] = {'shown': true};
    (json['appearance']! as Map)
      ..['arabicFont'] = 'lateef'
      ..['interfaceFont'] = 'lora'
      ..['words'] = {'translation.quran': false}
      ..remove('font');
    final (:settings, :lost) = AppSettings.recover(json);
    expect(lost, isEmpty);
    expect(settings.toJson(), const AppSettings(onboarded: true).toJson());
  });

  test('new settings start with the look and sound the app had', () {
    final s = AppSettings.tryParse(_saved()).valueOrNull!;
    expect(s.appearance.font, isNull);
    expect(s.appearance.animationSpeed, 100);
    expect(s.alarmDefaults.volume, 100);
    expect(s.notifications.adhanVolume, 100);
  });

  test('every preset maps to the sizes it had', () {
    for (final (name, widget) in [
      ('small', 14),
      ('medium', 16),
      ('large', 19),
    ]) {
      final old = _saved();
      (old['notifications']! as Map)['textSize'] = name;
      (old['widget']! as Map)['textSize'] = name;
      final s = AppSettings.tryParse(old).valueOrNull!;
      expect(s.widget.textSize, widget, reason: name);
    }
  });

  test('version 2 settings keep their colours', () {
    for (final wasMonochrome in [true, false]) {
      final saved = AppSettings.tryParse(_saved()).valueOrNull!.toJson()
        ..['schema'] = 2;
      (saved['appearance']! as Map<String, Object?>).addAll({
        'monochrome': wasMonochrome,
        'dynamicColor': true,
        'seedColor': 0xFF1F5FA8,
      });
      final look = AppSettings.tryParse(saved).valueOrNull!.appearance;
      expect(look.dynamicColor, !wasMonochrome);
      expect(
        look.seedColor,
        wasMonochrome ? AppearanceSettings.monochromeSeed : 0xFF1F5FA8,
      );
      expect(look.toJson(), isNot(contains('monochrome')));
    }
  });

  test('the first files, without widget or text size, still load', () {
    final old = _saved()..remove('widget');
    final notifications = old['notifications']! as Map
      ..remove('textSize')
      ..remove('extras');
    (notifications['persistent'] as Map)
      ..remove('hijri')
      ..remove('place')
      ..remove('sunrise');
    (old['appearance']! as Map).remove('monochrome');
    final s = AppSettings.tryParse(old).valueOrNull!;
    expect(s.notifications.color, NotificationColor.amber);
    expect(s.notifications.icon, NotificationIcon.moon);
    expect(s.notifications.look.toJson(), const ReminderLook().toJson());
    expect(s.notifications.persistent.showCountdown, isTrue);
    expect(s.widget.toJson(), const HomeWidgetSettings().toJson());
  });

  test('migrating changes nothing in the file read, and happens once', () {
    final old = _saved();
    final s = AppSettings.tryParse(old).valueOrNull!;
    expect(old, _saved());
    final saved = s.toJson();
    expect(saved['schema'], AppSettings.schemaVersion);
    final again = AppSettings.tryParse(jsonDecode(jsonEncode(saved)));
    expect(jsonEncode(again.valueOrNull!.toJson()), jsonEncode(saved));
  });

  test('version 3 settings get the city in the countdown, once', () {
    final json = jsonDecode(
      jsonEncode(const AppSettings().toJson()),
    ) as Map<String, Object?>;
    ((json['notifications']! as Map)['persistent'] as Map)['place'] = false;
    // Turned off by the user since then: it stays off.
    expect(
      AppSettings.tryParse(json)
          .valueOrNull!
          .notifications
          .persistent
          .showPlace,
      isFalse,
    );
    json['schema'] = 3;
    expect(
      AppSettings.tryParse(json)
          .valueOrNull!
          .notifications
          .persistent
          .showPlace,
      isTrue,
    );
  });

  test('version 4 settings follow the phone unless AM and PM were chosen', () {
    for (final (had24Hours, clock) in [
      (true, ClockFormat.system),
      (false, ClockFormat.twelveHours),
    ]) {
      final json = jsonDecode(
        jsonEncode(const AppSettings().toJson()),
      ) as Map<String, Object?>;
      json['schema'] = 4;
      (json['display']! as Map)
        ..remove('clock')
        ..['use24Hour'] = had24Hours;
      expect(AppSettings.tryParse(json).valueOrNull!.display.clock, clock);
    }
    expect(const DisplaySettings().clock, ClockFormat.system);
  });

  test('version 5 settings keep the accent that was picked', () {
    final json = jsonDecode(
      jsonEncode(
        const AppSettings(appearance: AppearanceSettings(seedColor: 0xFF5C6470))
            .toJson(),
      ),
    ) as Map<String, Object?>;
    json['schema'] = 5;
    final look = AppSettings.tryParse(json).valueOrNull!.appearance;
    // Gray is no longer among the ready ones, but whoever has it keeps it.
    expect(look.seedColor, 0xFF5C6470);
  });

  test('version 6 settings begin the week on Friday, unless it was chosen', () {
    DisplaySettings read(int firstWeekday, {required int schema}) {
      final json = jsonDecode(
        jsonEncode(
          AppSettings(
            display: DisplaySettings(
              firstWeekday: firstWeekday,
              showsOtherTimes: false,
            ),
          ).toJson(),
        ),
      ) as Map<String, Object?>;
      json['schema'] = schema;
      return AppSettings.tryParse(json).valueOrNull!.display;
    }

    expect(read(DateTime.saturday, schema: 6).firstWeekday, DateTime.friday);
    expect(read(DateTime.monday, schema: 6).firstWeekday, DateTime.monday);
    expect(read(DateTime.monday, schema: 6).showsOtherTimes, isTrue);
    // What is chosen from now on stays.
    final chosen = read(DateTime.saturday, schema: 7);
    expect(chosen.firstWeekday, DateTime.saturday);
    expect(chosen.showsOtherTimes, isFalse);
  });

  test('a choice that is gone does no harm to the others', () {
    final json = jsonDecode(
      jsonEncode(
        const AppSettings(appearance: AppearanceSettings(seedColor: 0xFF1F5FA8))
            .toJson(),
      ),
    ) as Map<String, Object?>;
    (json['appearance']! as Map)['followsDay'] = true;
    final look = AppSettings.tryParse(json).valueOrNull!.appearance;
    expect(look.seedColor, 0xFF1F5FA8);
  });
}
