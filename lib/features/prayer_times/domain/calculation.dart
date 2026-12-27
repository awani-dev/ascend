import 'package:ascend/features/prayer_times/domain/prayer.dart';

enum PrayerMethod {
  muslimWorldLeague('Muslim World League', 'رابطة العالم الإسلامي'),
  egyptian(
    'Egyptian General Authority of Survey',
    'الهيئة المصرية العامة للمساحة',
  ),
  ummAlQura('Umm al-Qura, Makkah', 'أم القرى، مكة المكرمة'),
  karachi(
    'University of Islamic Sciences, Karachi',
    'جامعة العلوم الإسلامية، كراتشي',
  ),
  northAmerica('ISNA, North America', 'الجمعية الإسلامية لأمريكا الشمالية'),
  moonsighting('Moonsighting Committee', 'لجنة رؤية الهلال'),
  algerian(
    'Algerian Ministry of Religious Affairs',
    'وزارة الشؤون الدينية والأوقاف الجزائرية',
  ),
  tunisian(
    'Tunisian Ministry of Religious Affairs',
    'وزارة الشؤون الدينية التونسية',
  ),
  moroccan(
    'Moroccan Ministry of Habous',
    'وزارة الأوقاف والشؤون الإسلامية المغربية',
  ),
  france('Musulmans de France (UOIF)', 'مسلمو فرنسا'),
  portugal('Islamic Community of Lisbon', 'الجماعة الإسلامية في لشبونة'),
  turkiye('Diyanet, Türkiye', 'رئاسة الشؤون الدينية، تركيا'),
  bosnian(
    'Islamic Community in Bosnia and Herzegovina',
    'المشيخة الإسلامية في البوسنة والهرسك',
  ),
  russia(
    'Spiritual Administration of Muslims of Russia',
    'الإدارة الدينية لمسلمي روسيا',
  ),
  kazakhstan(
    'Spiritual Administration of Muslims of Kazakhstan',
    'الإدارة الدينية لمسلمي كازاخستان',
  ),
  dubai('Dubai', 'دبي'),
  gulf('Gulf Region', 'منطقة الخليج'),
  kuwait('Kuwait', 'الكويت'),
  qatar('Qatar', 'قطر'),
  jordan('Jordan', 'الأردن'),
  malaysia('Malaysia (JAKIM)', 'ماليزيا'),
  singapore('Singapore (MUIS)', 'سنغافورة'),
  indonesian('Indonesia (Kemenag)', 'إندونيسيا'),
  tehran('Institute of Geophysics, Tehran', 'معهد الجيوفيزياء، طهران'),
  jafari('Jafari (Leva Institute, Qum)', 'الجعفري (معهد ليفا، قم)'),

  /// The angles that the user sets.
  custom('Own angles', 'زوايا خاصة');

  new(this._name, this._arabicName);

  /// Proper names of the issuing bodies. In other languages they stay as they
  /// are.
  final String _name;
  final String _arabicName;

  String nameFor(String languageCode) =>
      languageCode == 'ar' ? _arabicName : _name;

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
        'BA' => bosnian,
        'RU' => russia,
        'KZ' => kazakhstan,
        'MY' => malaysia,
        'SG' || 'BN' => singapore,
        'ID' => indonesian,
        _ => muslimWorldLeague,
      };
}

enum AsrMadhab {
  shafi,
  hanafi;

  static AsrMadhab suggestedFor(String? countryCode) => switch (countryCode) {
    'PK' || 'IN' || 'BD' || 'AF' || 'NP' || 'KZ' => hanafi,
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
    this.fajrAngle = defaultFajrAngle,
    this.ishaAngle = defaultIshaAngle,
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
    fajrAngle: _angle(json['fajrAngle'], defaultFajrAngle),
    ishaAngle: _angle(json['ishaAngle'], defaultIshaAngle),
  );

  /// Settings from before the angles have none.
  static double _angle(Object? json, double otherwise) =>
      ((json ?? otherwise) as num).toDouble().clamp(minAngle, maxAngle);

  /// Known methods lie between 12 and 20 degrees.
  static const double minAngle = 10;
  static const double maxAngle = 22;
  static const double defaultFajrAngle = 18;
  static const double defaultIshaAngle = 17;

  /// Largest manual correction offered, in minutes.
  static const maxAdjustment = 60;

  final PrayerMethod method;
  final AsrMadhab madhab;
  final HighLatitudeMode highLatitude;

  /// Manual per-prayer correction in minutes. Missing means zero.
  final Map<Prayer, int> adjustments;

  /// How far the sun is below the horizon, for [PrayerMethod.custom].
  final double fajrAngle;
  final double ishaAngle;

  int adjustmentFor(Prayer prayer) => adjustments[prayer] ?? 0;

  CalculationSettings copyWith({
    PrayerMethod? method,
    AsrMadhab? madhab,
    HighLatitudeMode? highLatitude,
    Map<Prayer, int>? adjustments,
    double? fajrAngle,
    double? ishaAngle,
  }) => CalculationSettings(
    method: method ?? this.method,
    madhab: madhab ?? this.madhab,
    highLatitude: highLatitude ?? this.highLatitude,
    adjustments: adjustments ?? this.adjustments,
    fajrAngle: fajrAngle ?? this.fajrAngle,
    ishaAngle: ishaAngle ?? this.ishaAngle,
  );

  Map<String, Object?> toJson() => {
    'method': method.name,
    'madhab': madhab.name,
    'highLatitude': highLatitude.name,
    'adjustments': {
      for (final MapEntry(:key, :value) in adjustments.entries) key.name: value,
    },
    'fajrAngle': fajrAngle,
    'ishaAngle': ishaAngle,
  };
}
