import 'package:flutter/material.dart';

import '../core/theme/nexus_colors.dart';

/// Held while the session is restored, so no screen has to render a half-known account.
///
/// The mark and nothing else — the same one the home screen was tapped, so opening the app
/// does not begin with something that looks unrelated to the icon.
///
/// No spinner: this is on screen for as long as one keychain read takes, and something that
/// appears and vanishes inside a few frames reads as a flicker rather than as progress.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  /// Roughly the size a home screen draws it at, rather than filling the page: this is the
  /// app announcing itself, not a picture of the app.
  static const double _size = 96;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NexusColors.of(context).pageSurface,
      body: const Center(
        child: Image(
          image: AssetImage('assets/icon/app_mark.png'),
          width: _size,
          height: _size,
          // The mark carries the product's name; a screen reader gets nothing useful from
          // knowing it is a square with letters in it.
          semanticLabel: 'NexusLibrary',
        ),
      ),
    );
  }
}
