import 'dart:convert';
import 'dart:io';

import 'package:ascend/core/format.dart';
import 'package:ascend/core/time.dart';
import 'package:ascend/features/settings/domain/display_settings.dart';
import 'package:ascend/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../tool/build_widget_texts.dart' as widget_texts;
import '../support/fakes.dart';

Map<String, String> _strings(AppLanguage language) {
  final json = jsonDecode(
    File('lib/l10n/app_${language.code}.arb').readAsStringSync(),
  ) as Map<String, Object?>;
  return {
    for (final MapEntry(:key, :value) in json.entries)
      if (!key.startsWith('@')) key: value! as String,
  };
}

Set<String> _placeholders(String text) => {
  for (final match in RegExp(r'\{([a-z]\w*)[,}]').allMatches(text)) match[1]!,
};

void main() {
  setUpAll(initializeDateFormatting);
  final english = _strings(AppLanguage.english);

  test('every language has every text, with its values', () {
    for (final language in AppLanguage.values) {
      final strings = _strings(language);
      expect(strings.keys.toSet(), english.keys.toSet(), reason: language.name);
      for (final MapEntry(:key, :value) in strings.entries) {
        expect(value.trim(), isNotEmpty, reason: '${language.name}: $key');
        expect(
          _placeholders(value),
          _placeholders(english[key]!),
          reason: '${language.name}: $key',
        );
      }
    }
  });

  test('a count is never shown as another one', () {
    for (final language in AppLanguage.values) {
      final l10n = lookupAppLocalizations(Locale(language.code));
      final format = Formatter(
        l10n,
        DisplaySettings(language: language),
        zones,
        phoneUses24Hours: true,
      );
      for (final count in [0, 1, 2, 3, 5, 11, 21, 22, 100]) {
        for (final text in [
          l10n.minutes(count),
          l10n.hours(count),
          l10n.seconds(count),
          l10n.ayahCount(count),
          l10n.datesChosen(count),
          l10n.days(count),
          l10n.daysInARow(count),
          l10n.versesReviewed(count),
          l10n.versesLearned(count),
          l10n.reviewVerses(count),
          l10n.learnVerses(count),
          l10n.dueTomorrow(count),
          l10n.aboutMinutes(count),
          if (count > 1) l10n.comesBackIn(count),
          if (count > 1) l10n.nextDue('X', count),
          if (count > 6) l10n.knowAlreadyHint(count),
          if (count > 6) l10n.reviewEvery(count),
        ]) {
          // Arabic has words for one and two.
          if (language == AppLanguage.arabic && (count == 1 || count == 2)) {
            expect(text, isNot(matches(r'\d')));
          } else {
            expect(
              RegExp(r'\d+').firstMatch(format.digits(text))?[0],
              '$count',
              reason: '${language.name}: $text',
            );
          }
        }
      }
    }
  });

  test('dates use the chosen numerals in every language', () {
    for (final language in AppLanguage.values) {
      for (final (arabic, digits) in [(false, '0-9'), (true, '٠-٩')]) {
        final format = Formatter(
          lookupAppLocalizations(Locale(language.code)),
          DisplaySettings(language: language, arabicDigits: arabic),
          zones,
          phoneUses24Hours: true,
        );
        final date = CivilDate(2026, 3, 10);
        for (final text in [
          format.fullDate(date),
          format.month(date),
          format.shortDate(date),
        ]) {
          expect(
            RegExp('[$digits]').hasMatch(text),
            isTrue,
            reason: '${language.name}: $text',
          );
          expect(
            RegExp(r'\p{Nd}', unicode: true)
                .allMatches(text)
                .every((m) => RegExp('[$digits]').hasMatch(m[0]!)),
            isTrue,
            reason: '${language.name}: $text',
          );
        }
      }
    }
  });

  test('Android and iOS know the same languages', () {
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    for (final language in AppLanguage.values) {
      final code = language.code;
      expect(
        plist,
        contains('<string>${code == 'zh' ? 'zh-Hans' : code}</string>'),
      );
      // Android still uses the old code of Indonesian.
      final folder = switch (code) {
        'en' => 'values',
        'id' => 'values-in',
        _ => 'values-$code',
      };
      final labels = File('android/app/src/main/res/$folder/strings.xml')
          .readAsStringSync();
      expect('<string '.allMatches(labels), hasLength(4), reason: folder);
    }
  });

  test('widget pickers show the translations of the app', () {
    final files = widget_texts.widgetTexts();
    expect(files, hasLength(AppLanguage.values.length + 1));
    for (final MapEntry(key: path, value: text) in files.entries) {
      expect(
        File(path).readAsStringSync(),
        text,
        reason: 'Run dart run tool/build_widget_texts.dart for $path',
      );
    }
  });
}
