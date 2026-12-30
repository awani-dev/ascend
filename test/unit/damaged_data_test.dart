import 'dart:convert';
import 'dart:io';

import 'package:ascend/core/data/databases.dart';
import 'package:ascend/core/data/user_backup.dart';
import 'package:ascend/features/alarms/data/sqlite_alarm_repository.dart';
import 'package:ascend/features/alarms/domain/alarm.dart';
import 'package:ascend/features/athkar/data/sqlite_tasbeeh_repository.dart';
import 'package:ascend/features/notifications/domain/replanner.dart';
import 'package:ascend/features/settings/data/preferences_settings_repository.dart';
import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:ascend/features/settings/domain/appearance_settings.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';

import '../support/fakes.dart';

final class _Preferences extends Fake implements SharedPreferencesAsync {
  final Map<String, Object> values = {};

  @override
  Future<String?> getString(String key) async => values[key] as String?;
  @override
  Future<void> setString(String key, String value) async => values[key] = value;
  @override
  Future<List<String>?> getStringList(String key) async =>
      values[key] as List<String>?;
  @override
  Future<void> setStringList(String key, List<String> value) async =>
      values[key] = value;
}

const _settings = AppSettings(
  onboarded: true,
  place: algiers,
  display: DisplaySettings(language: AppLanguage.french),
  appearance: AppearanceSettings(pureBlack: false),
);

Map<String, Object?> _json() =>
    jsonDecode(jsonEncode(_settings.toJson())) as Map<String, Object?>;

void main() {
  group('settings', () {
    late _Preferences preferences;
    late PreferencesSettingsRepository repository;

    setUp(() {
      preferences = _Preferences();
      repository = PreferencesSettingsRepository(preferences);
    });

    void store(Object? json) =>
        preferences.values['settings'] = jsonEncode(json);

    test('are read without a word when nothing is wrong', () async {
      store(_json());
      expect((await repository.load()).toJson(), _json());
      expect(await repository.lostParts(), isEmpty);
      expect(preferences.values.keys, ['settings']);
    });

    test('one unknown value costs its part only', () async {
      final json = _json();
      (json['appearance']! as Map<String, Object?>)['themeMode'] = 'gone';
      store(json);
      final settings = await repository.load();
      expect(settings.appearance.pureBlack, isTrue);
      expect(settings.place, algiers);
      expect(settings.display.language, AppLanguage.french);
      expect(settings.onboarded, isTrue);
      expect(await repository.lostParts(), {'appearance'});
    });

    test('what could not be read is kept word for word', () async {
      final json = _json()..['quran'] = 'gone';
      store(json);
      await repository.save(await repository.load());
      expect(preferences.values['settings.damaged'], jsonEncode(json));
      // The app is told until the user knows, also after a change.
      expect(await repository.lostParts(), {'quran'});
      await repository.acknowledgeLoss();
      await repository.load();
      expect(await repository.lostParts(), isEmpty);
    });

    test('text that was cut off does not stop the app', () async {
      preferences.values['settings'] = '{"schema": 4, "onbo';
      expect((await repository.load()).toJson(), const AppSettings().toJson());
      expect(await repository.lostParts(), contains(AppSettings.placePart));
      expect(preferences.values['settings.damaged'], '{"schema": 4, "onbo');
    });

    test('of a later version are read as far as possible', () async {
      store({..._json(), 'schema': 99, 'later': true});
      expect((await repository.load()).place, algiers);
      expect(await repository.lostParts(), isEmpty);
    });
  });

  group('planning', () {
    test('a lost place leaves the alarms of the phone alone', () async {
      final app = TestApp(
        now: DateTime.utc(2026, 12, 24, 12),
        settings: const AppSettings(onboarded: true),
      );
      app.store.lost = {AppSettings.placePart};
      await expectLater(
        app.services.replanner.run(),
        throwsA(isA<PlaceLost>()),
      );
      // Also after the user has read the message.
      await app.store.acknowledgeLoss();
      await expectLater(
        app.services.replanner.run(),
        throwsA(isA<PlaceLost>()),
      );
      expect(app.scheduler.plans, isEmpty);
      app.store.value = _settings;
      await app.services.replanner.run();
      expect(app.scheduler.plans.single.reminders, isNotEmpty);
    });

    test('someone new gets an empty plan', () async {
      final app = TestApp(
        now: DateTime.utc(2026, 12, 24, 12),
        settings: const AppSettings(),
      );
      await app.services.replanner.run();
      expect(app.scheduler.plans.single.alarms, isEmpty);
    });
  });

  group('alarms', () {
    late Database db;
    late SqliteAlarmRepository alarms;

    setUp(() async {
      db = openInMemoryUserDatabase();
      alarms = SqliteAlarmRepository(db);
      await alarms.save(const Alarm(id: AlarmId('good')));
      db
        ..execute("INSERT INTO alarm VALUES ('bad', '{}')")
        ..execute("INSERT INTO alarm VALUES ('cut', '{\"id')");
    });

    test('a damaged one does not hide the others, and is kept', () async {
      expect((await alarms.all()).map((a) => a.id.value), ['good']);
      expect((await alarms.damaged()).map((id) => id.value), ['bad', 'cut']);
      await alarms.delete(const AlarmId('bad'));
      expect((await alarms.damaged()).map((id) => id.value), ['cut']);
    });

    test('a damaged one does not spoil a backup', () async {
      final other = openInMemoryUserDatabase();
      final restored = UserBackup(other)
          .restore(UserBackup(db).write(_settings));
      expect(restored, isNotNull);
      expect(await SqliteAlarmRepository(other).all(), hasLength(1));
    });
  });

  test('a damaged count reads as none', () async {
    final db = openInMemoryUserDatabase()
      ..execute("INSERT INTO value VALUES ('tasbeeh', '{\"day\": 3}')");
    expect(await SqliteTasbeehRepository(db).load(), isNull);
  });

  test('an upgrade that fails leaves the database as it was', () {
    final db = sqlite3.openInMemory()
      ..execute('CREATE TABLE value(key TEXT PRIMARY KEY, text TEXT)')
      ..execute("INSERT INTO value VALUES ('quran.lastRead', 'not a verse')");
    expect(() => upgradeUserDatabase(db), throwsA(anything));
    expect(db.userVersion, 0);
    expect(
      db.select("SELECT name FROM sqlite_master WHERE type = 'table'"),
      hasLength(1),
    );
  });

  test('new databases have no prayer tracking table', () {
    final db = openInMemoryUserDatabase();
    expect(
      db.select("SELECT 1 FROM sqlite_master WHERE name = 'prayed'"),
      isEmpty,
    );
    expect(db.userVersion, 5);
  });

  test('upgrading drops prayer tracking and keeps alarms', () {
    final folder = Directory.systemTemp.createTempSync('ascend_db');
    addTearDown(() => folder.deleteSync(recursive: true));
    final path = '${folder.path}/user.db';
    // The tables as version 1 had them.
    sqlite3.open(path)
      ..execute('''
        CREATE TABLE alarm(id TEXT PRIMARY KEY, json TEXT);
        CREATE TABLE value(key TEXT PRIMARY KEY, text TEXT);
        CREATE TABLE prayed(day TEXT, prayer TEXT, PRIMARY KEY (day, prayer));
        INSERT INTO alarm VALUES ('a', '{}');
        INSERT INTO prayed VALUES ('2026-12-22', 'fajr');
      ''')
      ..userVersion = 1
      ..close();

    final db = openUserDatabase(path);
    addTearDown(db.close);
    expect(db.userVersion, 5);
    expect(db.select('SELECT id FROM alarm').single['id'], 'a');
    expect(
      db.select("SELECT 1 FROM sqlite_master WHERE name = 'prayed'"),
      isEmpty,
    );
  });
}
