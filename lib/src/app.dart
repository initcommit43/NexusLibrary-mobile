import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/nexus_theme.dart';
import 'features/settings/application/theme_choice.dart';
import 'features/update/application/build_support.dart';
import 'features/update/presentation/update_required_screen.dart';
import 'routing/app_router.dart';

/// Root of the widget tree.
///
/// The screens behind these routes are still placeholders: the tokens are settled and painted
/// here, but the layouts they compose into are not.
class NexusLibraryApp extends ConsumerWidget {
  const NexusLibraryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'NexusLibrary',
      routerConfig: ref.watch(appRouterProvider),
      theme: NexusTheme.light(),
      darkTheme: NexusTheme.dark(),
      // Following the OS is both the default and the fallback: the stored choice is read from
      // disk, and the first frame cannot wait on it.
      themeMode: ref.watch(themeChoiceProvider).value ?? ThemeMode.system,
      // Covers the whole app rather than sitting on a route: a build the deployment has
      // stopped answering to has nothing worth reaching behind it. Only a definite `false`
      // blocks — while the check is in flight, or if it failed, the app carries on.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        // Keyed to the app's theme, not the OS's: a reader who picks dark on a light phone
        // would otherwise get dark status bar glyphs on a dark page.
        value: Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: ref.watch(buildIsSupportedProvider).value == false
            ? const UpdateRequiredScreen()
            : child!,
      ),
    );
  }
}
