import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/update/application/build_support.dart';
import 'features/update/presentation/update_required_screen.dart';
import 'routing/app_router.dart';

/// Root of the widget tree.
///
/// Theming is intentionally absent: the design tokens are not settled yet, and guessing at
/// them now would mean rewriting every screen once they are. The screens behind these routes
/// are placeholders for the same reason.
class NexusLibraryApp extends ConsumerWidget {
  const NexusLibraryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'NexusLibrary',
      routerConfig: ref.watch(appRouterProvider),
      // Covers the whole app rather than sitting on a route: a build the deployment has
      // stopped answering to has nothing worth reaching behind it. Only a definite `false`
      // blocks — while the check is in flight, or if it failed, the app carries on.
      builder: (context, child) => ref.watch(buildIsSupportedProvider).value == false
          ? const UpdateRequiredScreen()
          : child!,
    );
  }
}
