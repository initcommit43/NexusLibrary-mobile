import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/theme/nexus_colors.dart';
import '../../../core/theme/nexus_spacing.dart';
import '../../../core/theme/nexus_type.dart';
import '../../../core/ui/inset_card.dart';
import '../../../core/ui/primary_button.dart';
import '../application/auth_controller.dart';
import '../application/outstanding_agreements.dart';
import '../domain/agreement.dart';
import 'widgets/auth_page.dart';

/// What stands between a returning reader and the app when a document they accepted has since
/// changed.
///
/// There is no dismissing it and no back: accepting or signing out are the only two answers,
/// which is what makes it a gate rather than a notice. Each document opens in the browser,
/// because the API serves a link rather than the text — until it serves the text, a copy in
/// the binary could drift from the version being accepted here.
class OutstandingAgreementsScreen extends ConsumerStatefulWidget {
  const OutstandingAgreementsScreen({super.key});

  @override
  ConsumerState<OutstandingAgreementsScreen> createState() =>
      _OutstandingAgreementsScreenState();
}

class _OutstandingAgreementsScreenState
    extends ConsumerState<OutstandingAgreementsScreen> {
  bool _accepting = false;
  Object? _failure;

  Future<void> _accept(List<AgreementDocument> documents) async {
    setState(() {
      _accepting = true;
      _failure = null;
    });
    try {
      await ref.read(outstandingAgreementsProvider.notifier).acceptAll(documents);
      // No navigation here: emptying the list is what lets the router through.
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() => _failure = failure);
      }
    } finally {
      if (mounted) {
        setState(() => _accepting = false);
      }
    }
  }

  Future<void> _open(AgreementDocument document) async {
    final uri = Uri.tryParse(document.url);
    if (uri == null) {
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final colours = NexusColors.of(context);
    final documents = ref.watch(outstandingAgreementsProvider).value ?? const [];

    return Scaffold(
      backgroundColor: colours.pageSurface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            top: authTopInset,
            left: NexusSpacing.screenMargin,
            right: NexusSpacing.screenMargin,
            bottom: NexusSpacing.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Before you carry on',
                style: NexusType.pageTitle.copyWith(color: colours.headingText),
              ),
              const SizedBox(height: NexusSpacing.xs),
              Text(
                'These have changed since you last signed in. Read them, then accept to '
                'carry on.',
                style: NexusType.bodySm.copyWith(color: colours.metaText),
              ),
              const SizedBox(height: NexusSpacing.lg),
              InsetCard(
                children: <Widget>[
                  for (final document in documents)
                    _DocumentRow(
                      label: _nameOf(document.document),
                      onPressed: () => _open(document),
                    ),
                ],
              ),
              if (_failure != null) ...<Widget>[
                const SizedBox(height: NexusSpacing.md),
                Text(
                  _failure is ApiFailure
                      ? (_failure! as ApiFailure).message
                      : 'That did not work. Please try again.',
                  style: NexusType.captionMd.copyWith(color: colours.metaText),
                ),
              ],
              const SizedBox(height: NexusSpacing.lg),
              PrimaryButton(
                label: 'Accept and carry on',
                busy: _accepting,
                onPressed: documents.isEmpty ? null : () => _accept(documents),
              ),
              const SizedBox(height: NexusSpacing.xs),
              // Refusing has to mean leaving, because there is nothing else here to do.
              AuthFooterLink(
                action: 'Sign out',
                onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The reader's name for a document, rather than the wire name the enum carries.
  static String _nameOf(Agreement document) => switch (document) {
    Agreement.terms => 'Terms of Service',
    Agreement.privacy => 'Privacy Policy',
    Agreement.eula => 'End User Licence Agreement',
    Agreement.cookies => 'Cookie Policy',
  };
}

class _DocumentRow extends StatelessWidget {
  const _DocumentRow({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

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
                style: NexusType.bodyMd.copyWith(color: colours.headingText),
              ),
              Icon(
                CupertinoIcons.chevron_forward,
                size: 14,
                color: colours.metaText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
