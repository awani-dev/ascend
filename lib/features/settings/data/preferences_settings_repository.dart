import 'dart:convert';

import 'package:ascend/features/settings/domain/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings as one versioned JSON document.
final class PreferencesSettingsRepository implements SettingsRepository {
  new(this._preferences);

  static const _key = 'settings';

  /// What was saved, word for word, when it could not be read.
  static const _damagedKey = 'settings.damaged';
  static const _lostKey = 'settings.lost';
  final SharedPreferencesAsync _preferences;

  @override
  Future<AppSettings> load() async {
    final text = await _preferences.getString(_key);
    if (text == null) return const AppSettings();
    Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      // Stays null, which is not a settings file either.
    }
    if (AppSettings.tryParse(json).valueOrNull case final settings?) {
      return settings;
    }
    // The next change writes over it.
    await _preferences.setString(_damagedKey, text);
    final (:settings, :lost) = AppSettings.recover(json);
    await _preferences.setStringList(_lostKey, [...lost]);
    return settings;
  }

  @override
  Future<Set<String>> lostParts() async => {
    ...?await _preferences.getStringList(_lostKey),
  };

  @override
  Future<void> acknowledgeLoss() async =>
      await _preferences.setStringList(_lostKey, [
        if ((await lostParts()).contains(AppSettings.placePart))
          AppSettings.placePart,
      ]);

  @override
  Future<void> save(AppSettings settings) =>
      _preferences.setString(_key, jsonEncode(settings.toJson()));
}
