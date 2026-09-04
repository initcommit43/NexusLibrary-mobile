import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _registerFontLicence();
  runApp(const ProviderScope(child: NexusLibraryApp()));
}

/// The SIL Open Font License requires the licence to travel with the font, so the bundled copy
/// is surfaced through the standard licence page rather than only sitting in the repository.
void _registerFontLicence() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(
      const <String>['Inter'],
      await rootBundle.loadString('assets/fonts/OFL.txt'),
    );
  });
}
