import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _files = {
  'Tanzil Quran text': 'tanzil.txt',
  'Quran translation and tafsir (QuranEnc.com)': 'quranenc.txt',
  'Amiri font': 'amiri.txt',
  'Amiri Quran font': 'amiri_quran.txt',
  'Scheherazade New font': 'scheherazade_new.txt',
  'Noto Naskh Arabic font': 'noto_naskh_arabic.txt',
  'Lateef font': 'lateef.txt',
  'Harmattan font': 'harmattan.txt',
  'Cairo font': 'cairo.txt',
  'Figtree font': 'figtree.txt',
  'Atkinson Hyperlegible font': 'atkinson_hyperlegible.txt',
  'Lora font': 'lora.txt',
  'Markazi Text font': 'markazi_text.txt',
  'Noto Kufi Arabic font': 'noto_kufi_arabic.txt',
  'IBM Plex Sans Arabic font': 'ibm_plex_sans_arabic.txt',
  'Tajawal font': 'tajawal.txt',
  'Aref Ruqaa font': 'aref_ruqaa.txt',
  'Inter font': 'inter.txt',
  'Nunito font': 'nunito.txt',
  'Lexend font': 'lexend.txt',
  'Morning and Evening Adhkar DB': 'seen_arabic.txt',
  'muslim_data_flutter (Hisn al-Muslim data)': 'hisn_almuslim.txt',
  'GeoNames': 'geonames.txt',
};

/// Adds bundled data and font licenses to Flutter's license page.
void registerBundledLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: name, value: file) in _files.entries) {
      final text = await rootBundle.loadString('assets/licenses/$file');
      yield LicenseEntryWithLineBreaks([name], text);
    }
  });
}
