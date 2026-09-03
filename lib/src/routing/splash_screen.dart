import 'package:flutter/material.dart';

/// Held while the session is restored, so no screen has to render a half-known account.
///
/// Placeholder: it will carry the app's mark once the design tokens are settled.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
