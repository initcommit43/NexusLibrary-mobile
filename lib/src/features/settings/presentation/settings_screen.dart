import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_palette.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../auth/application/auth_controller.dart';
import '../../home/domain/nexus_module.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../application/module_switches.dart';
import '../application/theme_choice.dart';
import 'widgets/delete_account_dialog.dart';

/// Everything v1 lets a reader change: their modules, their rows, their account, and the
/// look of the app.
///
/// Appearance sits last on purpose. A theme is chosen once and never looked at again, where
/// the account is what somebody comes here in a hurry for.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colours = NexusColors.of(context);

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            NexusSpacing.screenMargin,
            NexusSpacing.xs,
            NexusSpacing.screenMargin,
            NexusSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              GlassButton(
                icon: CupertinoIcons.chevron_back,
                onPressed: () => context.pop(),
              ),
              const SizedBox(height: NexusSpacing.md),
              Text(
                'Settings',
                style: NexusType.displayXl.copyWith(
                  color: colours.headingText,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -3,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: NexusSpacing.lg),
              const _Modules(),
              const SizedBox(height: NexusSpacing.lg),
              const _Section(
                label: 'Favourites',
                child: InsetCard(
                  children: <Widget>[
                    // The one thing here that wants a screen of its own: an order is
                    // rearranged by dragging. Not built yet.
                    _Row(label: 'Rearrange your rows', trailing: _Chevron()),
                  ],
                ),
              ),
              const SizedBox(height: NexusSpacing.lg),
              const _Account(),
              const SizedBox(height: NexusSpacing.lg),
              const _Appearance(),
            ],
          ),
        ),
      ),
    );
  }
}

/// A titled group: a small heading, then the card its rows sit in.
class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(left: NexusSpacing.md),
          child: Text(
            label,
            style: NexusType.captionMd.copyWith(color: colours.metaText),
          ),
        ),
        const SizedBox(height: NexusSpacing.xs),
        child,
      ],
    );
  }
}

class _Modules extends ConsumerWidget {
  const _Modules();

  /// Every medium the registry knows, in the order it lists them.
  static List<ModuleMediaType> get _media =>
      <ModuleMediaType>[for (final module in nexusModules) ...module.types];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switches = ref.watch(moduleSwitchesProvider);
    final disabled = switches.value?.disabled ?? const <MediaType>[];

    return _Section(
      label: 'Modules',
      child: InsetCard(
        children: <Widget>[
          for (final type in _media)
            _Row(
              label: type.label,
              // A switch per medium rather than per module: the deployment stores which
              // media types are off, and wanting anime but not manga is an ordinary case.
              trailing: Switch.adaptive(
                value: !disabled.contains(type.mediaType),
                onChanged: switches.isLoading
                    ? null
                    : (on) => ref
                          .read(moduleSwitchesProvider.notifier)
                          .setEnabled(type.mediaType, enabled: on),
              ),
            ),
        ],
      ),
    );
  }
}

class _Account extends ConsumerWidget {
  const _Account();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _Section(
      label: 'Account',
      child: InsetCard(
        children: <Widget>[
          // Reaches the endpoint but has nowhere to put what comes back: keeping a file
          // needs a share sheet, and that is a dependency rather than a screen.
          const _Row(label: 'Export your data', trailing: _Chevron()),
          _Row(
            label: 'Sign out',
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
          _Row(
            label: 'Delete account',
            destructive: true,
            // The router sends them to sign-in once the session goes, so there is nothing
            // to navigate to here.
            onPressed: () => DeleteAccountDialog.show(context),
          ),
        ],
      ),
    );
  }
}

class _Appearance extends ConsumerWidget {
  const _Appearance();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final choice = ref.watch(themeChoiceProvider);

    return _Section(
      label: 'Appearance',
      child: InsetCard(
        children: <Widget>[
          _Row(
            label: 'Dark mode',
            // A switch has two positions where the app has three states. Off means light
            // rather than "follow the OS", so touching this settles the question for good.
            trailing: Switch.adaptive(
              value: choice.value == ThemeMode.dark,
              onChanged: choice.isLoading
                  ? null
                  : (dark) => ref
                        .read(themeChoiceProvider.notifier)
                        .choose(dark ? ThemeMode.dark : ThemeMode.light),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    this.trailing,
    this.onPressed,
    this.destructive = false,
  });

  final String label;
  final Widget? trailing;
  final VoidCallback? onPressed;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);

    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        height: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NexusSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                label,
                style: NexusType.bodyMd.copyWith(
                  color: destructive ? NexusPalette.warning : colours.headingText,
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Icon(
    CupertinoIcons.chevron_forward,
    size: 14,
    color: NexusColors.of(context).metaText,
  );
}
