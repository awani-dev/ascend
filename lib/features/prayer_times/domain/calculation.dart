import 'package:ascend/features/prayer_times/domain/prayer.dart';

enum PrayerMethod {
  muslimWorldLeague('Muslim World League'),
  egyptian('Egyptian General Authority of Survey'),
  ummAlQura('Umm al-Qura, Makkah'),
  karachi('University of Islamic Sciences, Karachi'),
  northAmerica('ISNA, North America'),
  moonsighting('Moonsighting Committee'),
  algerian('Algerian Ministry of Religious Affairs'),
  tunisian('Tunisian Ministry of Religious Affairs'),
  moroccan('Moroccan Ministry of Habous'),
  france('Musulmans de France (UOIF)'),
  portugal('Islamic Community of Lisbon'),
  turkiye('Diyanet, Türkiye'),
  russia('Spiritual Administration of Muslims of Russia'),
  dubai('Dubai'),
  gulf('Gulf Region'),
  kuwait('Kuwait'),
  qatar('Qatar'),
  jordan('Jordan'),
  singapore('Singapore (MUIS)'),
  indonesian('Indonesia (Kemenag)'),
  tehran('Institute of Geophysics, Tehran'),
  jafari('Jafari (Leva Institute, Qum)');

  new(this.label);

  /// Proper name of the issuing body. Not translated.
  final String label;

  /// Offline suggestion from the ISO country code.
  static PrayerMethod suggestedFor(String? countryCode) =>
      switch (countryCode) {
        'DZ' => algerian,
        'TN' => tunisian,
        'MA' || 'EH' => moroccan,
        'EG' || 'LY' || 'SD' || 'SY' || 'LB' || 'IQ' || 'PS' => egyptian,
        'SA' || 'YE' => ummAlQura,
        'AE' => dubai,
        'KW' => kuwait,
        'QA' => qatar,
        'BH' || 'OM' => gulf,
        'JO' => jordan,
        'TR' => turkiye,
        'IR' => tehran,
        'PK' || 'IN' || 'BD' || 'AF' || 'LK' || 'NP' => karachi,
        'US' || 'CA' => northAmerica,
        'GB' || 'IE' => moonsighting,
        'FR' => france,
        'PT' => portugal,
        'RU' => russia,
        'SG' || 'MY' || 'BN' => singapore,
        'ID' => indonesian,
        _ => muslimWorldLeague,
      };
}

enum AsrMadhab {
  shafi,
  hanafi;

  static AsrMadhab suggestedFor(String? countryCode) => switch (countryCode) {
    'PK' || 'IN' || 'BD' || 'AF' || 'NP' => hanafi,
    _ => shafi,
  };
}

enum HighLatitudeMode {
  automatic,
  middleOfNight,
  seventhOfNight,
  twilightAngle,
}

/// Everything that affects computed times other than date and place.
final class CalculationSettings {
  const new({
    this.method = PrayerMethod.muslimWorldLeague,
    this.madhab = AsrMadhab.shafi,
    this.highLatitude = HighLatitudeMode.automatic,
    this.adjustments = const {},
  });

  factory suggestedFor(String? countryCode) => CalculationSettings(
    method: PrayerMethod.suggestedFor(countryCode),
    madhab: AsrMadhab.suggestedFor(countryCode),
  );

  factory fromJson(Map<String, Object?> json) => CalculationSettings(
    method: PrayerMethod.values.byName(json['method']! as String),
    madhab: AsrMadhab.values.byName(json['madhab']! as String),
    highLatitude: HighLatitudeMode.values.byName(
      json['highLatitude']! as String,
    ),
    adjustments: {
      for (final MapEntry(:key, :value)
          in (json['adjustments']! as Map<String, Object?>).entries)
        Prayer.values.byName(key): value! as int,
    },
  );

  /// Largest manual correction offered, in minutes.
  static const maxAdjustment = 60;

  final PrayerMethod method;
  final AsrMadhab madhab;
  final HighLatitudeMode highLatitude;

  /// Manual per-prayer correction in minutes. Missing means zero.
  final Map<Prayer, int> adjustments;

  int adjustmentFor(Prayer prayer) => adjustments[prayer] ?? 0;

  CalculationSettings copyWith({
    PrayerMethod? method,
    AsrMadhab? madhab,
    HighLatitudeMode? highLatitude,
    Map<Prayer, int>? adjustments,
  }) => CalculationSettings(
    method: method ?? this.method,
    madhab: madhab ?? this.madhab,
    highLatitude: highLatitude ?? this.highLatitude,
    adjustments: adjustments ?? this.adjustments,
  );

  Map<String, Object?> toJson() => {
    'method': method.name,
    'madhab': madhab.name,
    'highLatitude': highLatitude.name,
    'adjustments': {
      for (final MapEntry(:key, :value) in adjustments.entries) key.name: value,
    },
  };
}
