import 'package:flutter/cupertino.dart'
    show
        CupertinoActivityIndicator,
        CupertinoAlertDialog,
        CupertinoDialogAction,
        CupertinoIcons,
        showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/domain/media_type.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import 'widgets/settings_row.dart';
import '../../../routing/app_routes.dart';
import '../../auth/application/applicable_agreements.dart';
import '../../auth/application/auth_controller.dart';
import '../../home/domain/nexus_module.dart';
import '../../home/presentation/widgets/glass_button.dart';
import '../application/data_export.dart';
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
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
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
                    SettingsRow(label: 'Rearrange your rows', trailing: SettingsChevron()),
                  ],
                ),
              ),
              const SizedBox(height: NexusSpacing.lg),
              _Section(
                label: 'Content',
                child: InsetCard(
                  children: <Widget>[
                    SettingsRow(
                      label: 'Mature content',
                      trailing: const SettingsChevron(),
                      onPressed: () => context.pushNamed(AppRoute.matureContent.name),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: NexusSpacing.lg),
              const _Account(),
              const SizedBox(height: NexusSpacing.lg),
              const _Legal(),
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
            SettingsRow(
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
          SettingsRow(
            label: 'Username and email',
            trailing: const SettingsChevron(),
            onPressed: () => context.pushNamed(AppRoute.profileEdit.name),
          ),
          SettingsRow(
            label: 'Password',
            trailing: const SettingsChevron(),
            onPressed: () => context.pushNamed(AppRoute.passwordEdit.name),
          ),
          const _ExportRow(),
          SettingsRow(
            label: 'Sign out',
            onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
          ),
          SettingsRow(
            label: 'Clear your library',
            destructive: true,
            onPressed: () => context.pushNamed(AppRoute.clearLibrary.name),
          ),
          SettingsRow(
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

/// Fetches the copy of everything held about the reader and passes it to the device's own
/// sheet, which is the only place a phone has to put a file.
///
/// Stateful only to hold whether a request is in flight. The round trip is long enough that a
/// row which looked untouched would simply be tapped again.
class _ExportRow extends ConsumerStatefulWidget {
  const _ExportRow();

  @override
  ConsumerState<_ExportRow> createState() => _ExportRowState();
}

class _ExportRowState extends ConsumerState<_ExportRow> {
  bool _working = false;

  Future<void> _export() async {
    setState(() => _working = true);

    String? failure;
    try {
      await ref.read(dataExportProvider.notifier).share(origin: _sheetOrigin());
    } on ApiFailure catch (error) {
      failure = error.message;
    }

    if (!mounted) return;
    // The row stops working before the refusal is shown, not after it is dismissed: nothing
    // is still in flight behind that alert.
    setState(() => _working = false);
    if (failure != null) await _sayItFailed(failure);
  }

  /// Where an iPad should point the popover: this row, in the window's own coordinates.
  Rect? _sheetOrigin() {
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;

    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// The server's own words. Nothing has left the device when this shows, so there is nothing
  /// to undo and nothing to offer beyond trying again.
  Future<void> _sayItFailed(String message) => showCupertinoDialog<void>(
    context: context,
    builder: (context) => CupertinoAlertDialog(
      title: const Text('Could not export your data'),
      content: Padding(padding: const EdgeInsets.only(top: 8), child: Text(message)),
      actions: <Widget>[
        CupertinoDialogAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => SettingsRow(
    label: 'Export your data',
    onPressed: _working ? null : _export,
    // Drawn at the chevron's own size, so the row does not resize under the thumb.
    trailing: _working ? const CupertinoActivityIndicator(radius: 7) : const SettingsChevron(),
  );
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
          SettingsRow(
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

/// The documents the deployment asks this platform to accept, plus where the catalogue came
/// from.
///
/// The list is read from the server rather than written here: which documents apply is scoped
/// per platform there, so a native build is never offered the cookie policy. Each opens in the
/// browser, because the API serves a link and not the text — a copy compiled into the build
/// could drift from the version the account accepted.
class _Legal extends ConsumerWidget {
  const _Legal();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(applicableAgreementsProvider).value ?? const [];

    return _Section(
      label: 'Legal',
      child: InsetCard(
        children: <Widget>[
          for (final document in documents)
            SettingsRow(
              label: document.document.label,
              trailing: const SettingsChevron(),
              onPressed: () => _open(document.url),
            ),
          SettingsRow(
            label: 'Credits',
            trailing: const SettingsChevron(),
            onPressed: () => context.pushNamed(AppRoute.credits.name),
          ),
        ],
      ),
    );
  }

  Future<void> _open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
