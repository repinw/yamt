import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _painterLicenses = [
  ('feedback', 'assets/licenses/feedback-Apache-2.0.txt'),
  ('painter', 'assets/licenses/painter-BSD-2-Clause.txt'),
];

/// Adds the licenses of the code that draws on feedback pictures to the app's
/// license page. The code is copied, so Flutter does not list it by itself.
void registerPainterLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (package, asset) in _painterLicenses) {
      yield LicenseEntryWithLineBreaks([
        package,
      ], await rootBundle.loadString(asset));
    }
  });
}
