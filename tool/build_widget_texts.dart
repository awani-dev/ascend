// Repeats the few texts that the phone itself shows for the home screen
// widgets, in its widget picker and before the app is set up. The translations
// are the app's own, in lib/l10n.
//
// Run from the project folder: dart run tool/build_widget_texts.dart
import 'dart:convert';
import 'dart:io';

const _android = {
  'iconPrayer': 'ascend_widget_next',
  'widgetNextHint': 'ascend_widget_next_hint',
  'widgetDay': 'ascend_widget_day',
  'widgetDayHint': 'ascend_widget_day_hint',
  'chooseCity': 'ascend_widget_choose_city',
  'tapToOpen': 'ascend_widget_tap',
};
const _iosKeys = [..._sharedKeys, 'timesNeedUpdate'];
const _sharedKeys = [
  'iconPrayer',
  'widgetNextHint',
  'widgetDay',
  'widgetDayHint',
  'chooseCity',
  'tapToOpen',
];

void main() {
  for (final MapEntry(key: path, value: text) in widgetTexts().entries) {
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(text);
  }
}

/// Every generated file with its contents.
Map<String, String> widgetTexts() {
  final languages = <String, Map<String, dynamic>>{
    for (final file in Directory('lib/l10n').listSync().whereType<File>())
      if (RegExp(r'app_(\w+)\.arb$').firstMatch(file.path) case final match?)
        match[1]!: jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
  };
  return {
    for (final MapEntry(key: code, value: texts) in languages.entries)
      'packages/ascend_native/android/src/main/res/'
          'values${_androidSuffix(code)}/ascend_widgets.xml': _androidFile(
        texts,
        isMain: code == 'en',
      ),
    'ios/AscendWidget/Localizable.xcstrings': _iosFile(languages),
  };
}

// Android still uses the old code for Indonesian.
String _androidSuffix(String code) => switch (code) {
  'en' => '',
  'id' => '-in',
  _ => '-$code',
};

String _androidFile(Map<String, dynamic> texts, {required bool isMain}) {
  String escape(String text) =>
      text.replaceAll('&', '&amp;').replaceAll("'", r"\'");
  return [
    '<?xml version="1.0" encoding="utf-8"?>',
    if (isMain) '<!-- Made by tool/build_widget_texts.dart. -->',
    '<resources>',
    for (final MapEntry(:key, value: name) in _android.entries)
      '    <string name="$name">${escape(texts[key] as String)}</string>',
    '</resources>',
    '',
  ].join('\n');
}

/// Xcode's string catalog, in which the English text is the key.
String _iosFile(Map<String, Map<String, dynamic>> languages) {
  final english = languages['en']!;
  final others = languages.keys.where((code) => code != 'en').toList()..sort();
  final catalog = {
    'sourceLanguage': 'en',
    'strings': {
      for (final key in _iosKeys)
        english[key] as String: {
          'extractionState': 'manual',
          'localizations': {
            for (final code in others)
              code == 'zh' ? 'zh-Hans' : code: {
                'stringUnit': {
                  'state': 'translated',
                  'value': languages[code]![key],
                },
              },
          },
        },
    },
    'version': '1.0',
  };
  return '${const JsonEncoder.withIndent('  ').convert(catalog)}\n';
}
