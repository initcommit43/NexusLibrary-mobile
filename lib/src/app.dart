import 'package:flutter/material.dart';

/// Root of the widget tree.
///
/// Theme and routing are intentionally absent: the design tokens are not
/// settled yet, and guessing at them now would mean rewriting every screen
/// once they are. Everything visual below is a placeholder.
class NexusLibraryApp extends StatelessWidget {
  const NexusLibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'NexusLibrary',
      home: Scaffold(
        body: Center(child: Text('NexusLibrary')),
      ),
    );
  }
}
