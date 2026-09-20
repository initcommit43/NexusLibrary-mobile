import 'package:flutter/material.dart';

import '../core/theme/nexus_colors.dart';
import '../core/theme/nexus_type.dart';

/// Held while the session is restored, so no screen has to render a half-known account.
///
/// The mark and nothing else. There is no spinner: this is on screen for as long as one
/// keychain read takes, and something that appears and vanishes inside a few frames reads as
/// a flicker rather than as progress.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: Center(
        child: Text(
          'NexusLibrary',
          style: NexusType.pageTitle.copyWith(color: colours.headingText),
        ),
      ),
    );
  }
}
