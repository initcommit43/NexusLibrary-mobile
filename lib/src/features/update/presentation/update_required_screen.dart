import 'package:flutter/material.dart';

/// Shown in place of everything else when the deployment has stopped answering to this build.
///
/// Placeholder: what it says and where it sends someone are design decisions, and on iOS that
/// depends on how the app is distributed, which is not settled.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Update required')));
  }
}
