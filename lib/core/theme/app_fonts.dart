import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Font families bundled in `assets/fonts` (declared in pubspec.yaml).
abstract final class AppFonts {
  /// Wide, characterful display face for headings and card titles.
  /// Bundled weights: 700 and 800.
  static const String display = 'Syne';

  /// Clean geometric sans for all other text (set as the theme default).
  /// Bundled weights: 400, 500, 600 and 700.
  static const String body = 'SpaceGrotesk';

  /// Adds the fonts' SIL Open Font Licences to Flutter's licence page.
  static void registerLicenses() {
    LicenseRegistry.addLicense(() async* {
      for (final (family, file) in const [
        ('Syne', 'assets/fonts/Syne-OFL.txt'),
        ('Space Grotesk', 'assets/fonts/SpaceGrotesk-OFL.txt'),
      ]) {
        yield LicenseEntryWithLineBreaks([
          family,
        ], await rootBundle.loadString(file));
      }
    });
  }
}
