import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _files = {
  'Cairo font': 'cairo.txt',
  'Inter font': 'inter.txt',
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
